`timescale 1ns/1ps
module jump_link_tb;
    reg clock = 0;
    reg reset = 1;
    wire [7:0] serial_out;
    wire serial_rden, serial_wren;
    integer i, passed = 0, failed = 0;
    reg [31:0] expected_rom [0:255];
    always #10 clock = ~clock;
    processor dut (
        .clock(clock), .reset(reset), .serial_in(8'b0),
        .serial_valid_in(1'b0), .serial_ready_in(1'b1),
        .serial_out(serial_out), .serial_rden_out(serial_rden),
        .serial_wren_out(serial_wren)
    );
    function [31:0] address(input integer index);
        address = 32'h00400000 + 4*index;
    endfunction
    task put_inst(input integer index, input [31:0] inst);
        begin
            expected_rom[index] = inst;
            dut.instruction_memory.rom[index] =
                {inst[7:0],inst[15:8],inst[23:16],inst[31:24]};
        end
    endtask
    function [31:0] stored_word(input [31:0] addr);
        integer index;
        begin
            index = addr[11:2];
            if (addr[31:16] == 16'h1000)
                stored_word = {dut.data_mem.data_seg.mem3[index],
                    dut.data_mem.data_seg.mem2[index],
                    dut.data_mem.data_seg.mem1[index],
                    dut.data_mem.data_seg.mem0[index]};
            else if (addr[31:16] == 16'h7fff)
                stored_word = {dut.data_mem.stack_seg.mem3[index],
                    dut.data_mem.stack_seg.mem2[index],
                    dut.data_mem.stack_seg.mem1[index],
                    dut.data_mem.stack_seg.mem0[index]};
            else stored_word = 32'hxxxxxxxx;
        end
    endfunction

    task check_step(input integer index, input integer next_index,
        input jt, input rw, input mw, input mr, input link, input ra,
        input [4:0] dest, input [31:0] wb, input [5:0] func,
        input [31:0] ea, input [31:0] store_value, input string name);
        reg ok;
        begin
            ok = (dut.pc_current === address(index)) &&
                 (dut.instruction === expected_rom[index]) &&
                 (dut.pc_plus4 === address(index+1)) &&
                 (dut.pc_next === address(next_index)) &&
                 (dut.branch_taken === 1'b0) && (dut.branch === 1'b0) &&
                 (dut.jump === jt) && (dut.jump_taken === jt) &&
                 (dut.alu_func === func) && (dut.reg_write === rw) &&
                 (dut.mem_write === mw) && (dut.mem_read === mr) &&
                 (dut.mem_to_reg === mr) &&
                 (dut.link_writeback === link) && (dut.link_to_ra === ra);
            if (jt) begin
                ok = ok && (dut.jump_target === address(next_index)) &&
                     (dut.alu_src === 1'b0) && (dut.lui_writeback === 1'b0);
                if (func == 6'd58)
                    ok = ok && (dut.jump_immediate_target === address(next_index));
                if (func == 6'd59)
                    ok = ok && (dut.read_data1 === address(next_index));
            end
            if (link) ok = ok && (wb === address(index+1)) &&
                     (dut.reg_dst === !ra);
            @(negedge clock); #1;
            if (rw) ok = ok && (dut.write_addr === dest) && (dut.write_data === wb);
            if (mw || mr) ok = ok && (dut.alu_result === ea) && (dut.mem_size === 2'b11);
            if (mr) ok = ok && (dut.memory_read_data === wb);
            if (mw) ok = ok && (dut.read_data2 === store_value);
            $display("%s PC=%08h INST=%08h jump=%b link=%b dest=%0d WB=%08h next=%08h",
                name,dut.pc_current,dut.instruction,dut.jump_taken,dut.link_writeback,
                dut.write_addr,dut.write_data,dut.pc_next);
            @(posedge clock); #1;
            ok = ok && (dut.pc_current === address(next_index)) &&
                 (dut.instruction === expected_rom[next_index]);
            if (rw && dest != 0) ok = ok && (dut.regfile.registers[dest] === wb);
            if (mw) ok = ok && (stored_word(ea) === store_value);
            ok = ok && (serial_wren === 1'b0) && (serial_rden === 1'b0);
            if (ok) begin passed = passed + 1; $display("PASS: %s",name); end
            else begin failed = failed + 1; $display("FAIL: %s",name); end
        end
    endtask
    initial begin
        $dumpfile("jump_link_tb.vcd");
        $dumpvars(0,jump_link_tb);
        #1;
        for (i=0; i<256; i=i+1) put_inst(i,32'h00000000);
        put_inst(0,32'h20080000); // poison sentinel
        put_inst(1,32'h20090000); // return counter
        put_inst(2,32'h3C1D7FFF); // stack base
        put_inst(3,32'h37BD0FF0); // stack pointer
        put_inst(4,32'h0C100028); // JAL outer call
        put_inst(5,32'h21290001); // first return PC+4
        put_inst(6,32'h3C0A0040); // indirect target upper
        put_inst(7,32'h354A00C0); // indirect target lower
        put_inst(8,32'h01408009); // JALR custom link s0
        put_inst(9,32'h21290001); // second return PC+4
        put_inst(10,32'h0C100028); // JAL repeat call
        put_inst(11,32'h21290001); // third return PC+4
        put_inst(12,32'h3C0A0040); // target upper
        put_inst(13,32'h354A00E0); // target lower
        put_inst(14,32'h0140F809); // JALR ra
        put_inst(15,32'h21290001); // fourth return PC+4
        put_inst(16,32'h3C0A0040); // target upper
        put_inst(17,32'h354A00F0); // target lower
        put_inst(18,32'h01400009); // JALR zero link
        put_inst(19,32'h21080063); // SKIP poison
        put_inst(20,32'h3C0B1000); // data base
        put_inst(21,32'h3C0A0040); // target upper
        put_inst(22,32'h354A0100); // target lower
        put_inst(23,32'hAD6A0000); // store target
        put_inst(24,32'h8D6D0000); // load target
        put_inst(25,32'h01A08809); // JALR immediately after LW
        put_inst(26,32'h21290001); // fifth return PC+4
        put_inst(27,32'h08100046); // jump to final pending JAL
        put_inst(40,32'h27BDFFFC); // push stack
        put_inst(41,32'hAFBF0000); // save outer link
        put_inst(42,32'h0C10002E); // nested JAL
        put_inst(43,32'h8FBF0000); // restore outer link
        put_inst(44,32'h27BD0004); // pop stack
        put_inst(45,32'h03E00008); // outer JR return
        put_inst(46,32'h200E0007); // nested function body
        put_inst(47,32'h03E00008); // nested JR return
        put_inst(48,32'h22120000); // consume custom link immediately
        put_inst(49,32'h02000008); // JR custom link
        put_inst(56,32'h23F30000); // consume ra link immediately
        put_inst(57,32'h03E00008); // JR ra
        put_inst(60,32'h200C0001); // read zero after JALR
        put_inst(61,32'h08100014); // continue after zero link
        put_inst(64,32'h22340000); // consume loaded-target link
        put_inst(65,32'h02200008); // JR loaded-target link
        put_inst(70,32'h0C100048); // pending JAL reset test
        put_inst(71,32'h21080063); // SKIP poison
        put_inst(72,32'h08100048); // unused target
        repeat (10) @(negedge clock);
        #1; reset = 0;
        @(posedge clock); #1;
        check_step(0,1,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd8,32'h00000000,6'd32,32'h00000000,32'h00000000,"poison sentinel");
        check_step(1,2,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd9,32'h00000000,6'd32,32'h00000000,32'h00000000,"return counter");
        check_step(2,3,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd29,32'h7FFF0000,6'd32,32'h00000000,32'h00000000,"stack base");
        check_step(3,4,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd29,32'h7FFF0FF0,6'd37,32'h00000000,32'h00000000,"stack pointer");
        check_step(4,40,1'b1,1'b1,1'b0,1'b0,1'b1,1'b1,5'd31,32'h00400014,6'd58,32'h00000000,32'h00000000,"JAL outer call");
        check_step(40,41,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd29,32'h7FFF0FEC,6'd33,32'h00000000,32'h00000000,"push stack");
        check_step(41,42,1'b0,1'b0,1'b1,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd32,32'h7FFF0FEC,32'h00400014,"save outer link");
        check_step(42,46,1'b1,1'b1,1'b0,1'b0,1'b1,1'b1,5'd31,32'h004000AC,6'd58,32'h00000000,32'h00000000,"nested JAL");
        check_step(46,47,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd14,32'h00000007,6'd32,32'h00000000,32'h00000000,"nested function body");
        check_step(47,43,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,32'h00000000,32'h00000000,"nested JR return");
        check_step(43,44,1'b0,1'b1,1'b0,1'b1,1'b0,1'b0,5'd31,32'h00400014,6'd32,32'h7FFF0FEC,32'h00000000,"restore outer link");
        check_step(44,45,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd29,32'h7FFF0FF0,6'd33,32'h00000000,32'h00000000,"pop stack");
        check_step(45,5,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,32'h00000000,32'h00000000,"outer JR return");
        check_step(5,6,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd9,32'h00000001,6'd32,32'h00000000,32'h00000000,"first return PC+4");
        check_step(6,7,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd10,32'h00400000,6'd32,32'h00000000,32'h00000000,"indirect target upper");
        check_step(7,8,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd10,32'h004000C0,6'd37,32'h00000000,32'h00000000,"indirect target lower");
        check_step(8,48,1'b1,1'b1,1'b0,1'b0,1'b1,1'b0,5'd16,32'h00400024,6'd59,32'h00000000,32'h00000000,"JALR custom link s0");
        check_step(48,49,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd18,32'h00400024,6'd32,32'h00000000,32'h00000000,"consume custom link immediately");
        check_step(49,9,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,32'h00000000,32'h00000000,"JR custom link");
        check_step(9,10,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd9,32'h00000002,6'd32,32'h00000000,32'h00000000,"second return PC+4");
        check_step(10,40,1'b1,1'b1,1'b0,1'b0,1'b1,1'b1,5'd31,32'h0040002C,6'd58,32'h00000000,32'h00000000,"JAL repeat call");
        check_step(40,41,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd29,32'h7FFF0FEC,6'd33,32'h00000000,32'h00000000,"push stack");
        check_step(41,42,1'b0,1'b0,1'b1,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd32,32'h7FFF0FEC,32'h0040002C,"save outer link");
        check_step(42,46,1'b1,1'b1,1'b0,1'b0,1'b1,1'b1,5'd31,32'h004000AC,6'd58,32'h00000000,32'h00000000,"nested JAL");
        check_step(46,47,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd14,32'h00000007,6'd32,32'h00000000,32'h00000000,"nested function body");
        check_step(47,43,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,32'h00000000,32'h00000000,"nested JR return");
        check_step(43,44,1'b0,1'b1,1'b0,1'b1,1'b0,1'b0,5'd31,32'h0040002C,6'd32,32'h7FFF0FEC,32'h00000000,"restore outer link");
        check_step(44,45,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd29,32'h7FFF0FF0,6'd33,32'h00000000,32'h00000000,"pop stack");
        check_step(45,11,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,32'h00000000,32'h00000000,"outer JR return");
        check_step(11,12,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd9,32'h00000003,6'd32,32'h00000000,32'h00000000,"third return PC+4");
        check_step(12,13,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd10,32'h00400000,6'd32,32'h00000000,32'h00000000,"target upper");
        check_step(13,14,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd10,32'h004000E0,6'd37,32'h00000000,32'h00000000,"target lower");
        check_step(14,56,1'b1,1'b1,1'b0,1'b0,1'b1,1'b0,5'd31,32'h0040003C,6'd59,32'h00000000,32'h00000000,"JALR ra");
        check_step(56,57,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd19,32'h0040003C,6'd32,32'h00000000,32'h00000000,"consume ra link immediately");
        check_step(57,15,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,32'h00000000,32'h00000000,"JR ra");
        check_step(15,16,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd9,32'h00000004,6'd32,32'h00000000,32'h00000000,"fourth return PC+4");
        check_step(16,17,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd10,32'h00400000,6'd32,32'h00000000,32'h00000000,"target upper");
        check_step(17,18,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd10,32'h004000F0,6'd37,32'h00000000,32'h00000000,"target lower");
        check_step(18,60,1'b1,1'b1,1'b0,1'b0,1'b1,1'b0,5'd0,32'h0040004C,6'd59,32'h00000000,32'h00000000,"JALR zero link");
        check_step(60,61,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd12,32'h00000001,6'd32,32'h00000000,32'h00000000,"read zero after JALR");
        check_step(61,20,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd58,32'h00000000,32'h00000000,"continue after zero link");
        check_step(20,21,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd11,32'h10000000,6'd32,32'h00000000,32'h00000000,"data base");
        check_step(21,22,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd10,32'h00400000,6'd32,32'h00000000,32'h00000000,"target upper");
        check_step(22,23,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd10,32'h00400100,6'd37,32'h00000000,32'h00000000,"target lower");
        check_step(23,24,1'b0,1'b0,1'b1,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd32,32'h10000000,32'h00400100,"store target");
        check_step(24,25,1'b0,1'b1,1'b0,1'b1,1'b0,1'b0,5'd13,32'h00400100,6'd32,32'h10000000,32'h00000000,"load target");
        check_step(25,64,1'b1,1'b1,1'b0,1'b0,1'b1,1'b0,5'd17,32'h00400068,6'd59,32'h00000000,32'h00000000,"JALR immediately after LW");
        check_step(64,65,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd20,32'h00400068,6'd32,32'h00000000,32'h00000000,"consume loaded-target link");
        check_step(65,26,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,32'h00000000,32'h00000000,"JR loaded-target link");
        check_step(26,27,1'b0,1'b1,1'b0,1'b0,1'b0,1'b0,5'd9,32'h00000005,6'd32,32'h00000000,32'h00000000,"fifth return PC+4");
        check_step(27,70,1'b1,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd58,32'h00000000,32'h00000000,"jump to final pending JAL");
        if (dut.regfile.registers[8] !== 32'h00000000 ||
            dut.regfile.registers[9] !== 32'h00000005 ||
            dut.regfile.registers[10] !== 32'h00400100 ||
            dut.regfile.registers[11] !== 32'h10000000 ||
            dut.regfile.registers[12] !== 32'h00000001 ||
            dut.regfile.registers[13] !== 32'h00400100 ||
            dut.regfile.registers[14] !== 32'h00000007 ||
            dut.regfile.registers[16] !== 32'h00400024 ||
            dut.regfile.registers[17] !== 32'h00400068 ||
            dut.regfile.registers[18] !== 32'h00400024 ||
            dut.regfile.registers[19] !== 32'h0040003C ||
            dut.regfile.registers[20] !== 32'h00400068 ||
            dut.regfile.registers[29] !== 32'h7FFF0FF0 ||
            dut.regfile.registers[31] !== 32'h0040003C ||
            stored_word(32'h7FFF0FEC) !== 32'h0040002C ||
            stored_word(32'h10000000) !== 32'h00400100)
            $fatal(1,"Final architectural state incorrect");
        // Interrupt a pending JAL before its committing rising edge.
        if (dut.pc_current !== address(70) || dut.jump_taken !== 1'b1 ||
            dut.link_writeback !== 1'b1 || dut.write_addr !== 5'd31 ||
            dut.write_data !== address(71)) $fatal(1,"Pending JAL setup failed");
        @(negedge clock); #1; reset = 1; #1;
        if (dut.jump_taken !== 1'b0) $fatal(1,"Jump not suppressed during reset");
        @(posedge clock); #1;
        if (dut.pc_current !== 32'h003FFFFC || dut.instruction !== 32'h0 ||
            dut.pc_next !== 32'h00400000 || dut.regfile.registers[31] !== address(15))
            $fatal(1,"Reset during JAL failed or changed ra");
        @(negedge clock); #1; reset = 0;
        @(posedge clock); #1;
        if (dut.pc_current !== address(0) || dut.instruction !== expected_rom[0])
            $fatal(1,"Restart fetch failed");
        $display("Reset/restart and final state checks passed");
        $display("==========================================");
        $display("Total Tests : %0d",passed+failed);
        $display("Passed      : %0d",passed);
        $display("Failed      : %0d",failed);
        if (failed != 0 || passed != 51) $fatal(1,"LINK TESTS FAILED");
        $display("ALL 51 JUMP AND LINK CHECKS PASSED");
        $finish;
    end
    initial begin
        #10000;
        $fatal(1,"Testbench timeout");
    end
endmodule
