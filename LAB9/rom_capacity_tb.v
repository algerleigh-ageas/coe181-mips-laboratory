`timescale 1ns/1ps
module rom_capacity_tb;
    reg clock=0, reset=1;
    wire [7:0] serial_out;
    wire serial_rden,serial_wren;
    integer i,passed=0,failed=0;
    reg [31:0] expected_rom [0:1023];
    always #10 clock=~clock;
    processor dut (.clock(clock),.reset(reset),.serial_in(8'b0),
        .serial_valid_in(1'b0),.serial_ready_in(1'b1),.serial_out(serial_out),
        .serial_rden_out(serial_rden),.serial_wren_out(serial_wren));
    function [31:0] address(input integer index);
        address=32'h00400000+4*index;
    endfunction
    task put_inst(input integer index,input [31:0] inst);
        begin
            expected_rom[index]=inst;
            dut.instruction_memory.rom[index]={inst[7:0],inst[15:8],inst[23:16],inst[31:24]};
        end
    endtask
    task check_step(input integer index,input integer next_index,input reg rw,
        input [4:0] dest,input [31:0] wb);
        reg ok;
        begin
            ok=(dut.pc_current===address(index))&&(dut.instruction===expected_rom[index])&&
                (dut.pc_next===address(next_index))&&(dut.reg_write===rw)&&
                (dut.jump_taken===!rw)&&(dut.branch_taken===1'b0)&&
                (dut.mem_read===1'b0)&&(dut.mem_write===1'b0)&&
                (dut.link_writeback===1'b0)&&(serial_wren===1'b0)&&(serial_rden===1'b0);
            if (rw) ok=ok&&(dut.write_addr===dest)&&(dut.write_data===wb);
            $display("word=%0d PC=%08h INST=%08h NEXT=%08h expected=%08h",index,dut.pc_current,dut.instruction,dut.pc_next,address(next_index));
            @(posedge clock); #1;
            ok=ok&&(dut.pc_current===address(next_index))&&(dut.instruction===expected_rom[next_index]);
            if (rw) ok=ok&&(dut.regfile.registers[dest]===wb);
            if (ok===1'b1) begin passed=passed+1; $display("PASS: ROM word %0d",index); end
            else begin failed=failed+1; $display("FAIL: ROM word %0d",index); end
        end
    endtask
    initial begin
        $dumpfile("rom_capacity_tb.vcd"); $dumpvars(0,rom_capacity_tb);
        #1;
        for (i=0;i<1024;i=i+1) put_inst(i,32'h00000000);
        put_inst(0,32'h081000FF);
        put_inst(1,32'h20091234);
        put_inst(2,32'h08100002);
        put_inst(255,32'h200800FF);
        put_inst(256,32'h21080001);
        put_inst(257,32'h081001FF);
        put_inst(511,32'h210800FF);
        put_inst(512,32'h21080001);
        put_inst(513,32'h081002FF);
        put_inst(767,32'h210800FF);
        put_inst(768,32'h21080001);
        put_inst(769,32'h081003FF);
        put_inst(1023,32'h08100001);
        #199; reset=0; @(posedge clock); #1;
        check_step(0,255,1'b0,5'd0,32'h00000000);
        check_step(255,256,1'b1,5'd8,32'h000000FF);
        check_step(256,257,1'b1,5'd8,32'h00000100);
        check_step(257,511,1'b0,5'd0,32'h00000000);
        check_step(511,512,1'b1,5'd8,32'h000001FF);
        check_step(512,513,1'b1,5'd8,32'h00000200);
        check_step(513,767,1'b0,5'd0,32'h00000000);
        check_step(767,768,1'b1,5'd8,32'h000002FF);
        check_step(768,769,1'b1,5'd8,32'h00000300);
        check_step(769,1023,1'b0,5'd0,32'h00000000);
        check_step(1023,1,1'b0,5'd0,32'h00000000);
        check_step(1,2,1'b1,5'd9,32'h00001234);
        check_step(2,2,1'b0,5'd0,32'h00000000);
        if (dut.regfile.registers[8]!==32'd768 || dut.regfile.registers[9]!==32'h1234)
            $fatal(1,"ROM final state incorrect");
        $display("Total Tests : %0d",passed+failed);
        $display("Passed      : %0d",passed);
        $display("Failed      : %0d",failed);
        if (failed!=0 || passed!=13) $fatal(1,"ROM CAPACITY TESTS FAILED");
        $display("ALL 13 ROM CAPACITY CHECKS PASSED"); $finish;
    end
    initial begin #10000; $fatal(1,"ROM test timeout"); end
endmodule
