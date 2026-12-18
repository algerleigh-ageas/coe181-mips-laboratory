`timescale 1ns/1ps
module jump_basic_tb;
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
    function [31:0] memory_word(input dummy);
        memory_word = {dut.data_mem.data_seg.mem3[0],
                       dut.data_mem.data_seg.mem2[0],
                       dut.data_mem.data_seg.mem1[0],
                       dut.data_mem.data_seg.mem0[0]};
    endfunction
    task check_step(input integer index, input integer next_index,
        input bt, input jt, input rw, input mw, input mr,
        input [4:0] dest, input [31:0] wb,
        input [5:0] func, input verify_mem, input [31:0] mem_expected,
        input string name);
        reg ok;
        reg [31:0] inst;
        begin
            inst = expected_rom[index];
            ok = (dut.pc_current === address(index)) &&
                 (dut.instruction === inst) &&
                 (dut.pc_plus4 === address(index+1)) &&
                 (dut.pc_next === address(next_index)) &&
                 (dut.branch === bt) && (dut.branch_taken === bt) &&
                 (dut.jump === jt) && (dut.jump_taken === jt) &&
                 (dut.alu_func === func) &&
                 (dut.reg_write === rw) && (dut.mem_write === mw) &&
                 (dut.mem_read === mr) && (dut.mem_to_reg === mr);
            if (jt) begin
                ok = ok && (dut.jump_target === address(next_index)) &&
                     (dut.alu_src === 1'b0) && (dut.imm_zero_ext === 1'b0) &&
                     (dut.lui_writeback === 1'b0) && (dut.pc_after_branch === address(index+1));
                if (func == 6'd58)
                    ok = ok && (dut.jump_immediate_target === address(next_index));
                if (func == 6'd59)
                    ok = ok && (dut.read_data1 === address(next_index));
            end
            @(negedge clock); #1;
            if (rw) ok = ok && (dut.write_addr === dest) && (dut.write_data === wb);
            if (mw || mr) ok = ok && (dut.alu_result === 32'h10000000) &&
                                      (dut.mem_size === 2'b11);
            if (mr) ok = ok && (dut.memory_read_data === wb);
            if (mw) ok = ok && (dut.read_data2 === mem_expected);
            $display("%s PC=%08h INST=%08h branch=%b jump=%b next=%08h expected=%08h",
                name,dut.pc_current,dut.instruction,dut.branch_taken,dut.jump_taken,
                dut.pc_next,address(next_index));
            @(posedge clock); #1;
            ok = ok && (dut.pc_current === address(next_index)) &&
                 (dut.instruction === expected_rom[next_index]);
            if (rw && dest != 0) ok = ok && (dut.regfile.registers[dest] === wb);
            if (verify_mem) ok = ok && (memory_word(1'b0) === mem_expected);
            ok = ok && (serial_wren === 1'b0) && (serial_rden === 1'b0);
            if (ok) begin passed = passed + 1; $display("PASS: %s",name); end
            else begin failed = failed + 1; $display("FAIL: %s",name); end
        end
    endtask
    initial begin
        $dumpfile("jump_basic_tb.vcd");
        $dumpvars(0,jump_basic_tb);
        #1;
        for (i=0; i<256; i=i+1) put_inst(i,32'h00000000);
        put_inst(0,32'h20080000); // initialize poison sentinel
        put_inst(1,32'h3C090040); // load JR target upper
        put_inst(2,32'h35290020); // load JR target lower
        put_inst(3,32'h08100006); // J forward skips writes
        put_inst(4,32'h21080063); // SKIP register poison
        put_inst(5,32'h21080063); // SKIP register poison
        put_inst(6,32'h01200008); // JR forward through t1
        put_inst(7,32'h21080063); // SKIP register poison
        put_inst(8,32'h200A0003); // initialize direct jump loop
        put_inst(9,32'h214AFFFF); // direct jump loop decrement
        put_inst(10,32'h11400002); // BEQ exit direct loop
        put_inst(11,32'h08100009); // J backward loop
        put_inst(12,32'h21080063); // SKIP register poison
        put_inst(13,32'h3C0B1000); // data base
        put_inst(14,32'h3C0C0040); // memory target upper
        put_inst(15,32'h358C0050); // memory target lower
        put_inst(16,32'hAD6C0000); // SW jump target
        put_inst(17,32'h8D6D0000); // LW jump target
        put_inst(18,32'h01A00008); // JR immediately after LW
        put_inst(19,32'hAD680000); // SKIP memory poison
        put_inst(20,32'h3C1F0040); // ra upper
        put_inst(21,32'h37FF0064); // ra lower
        put_inst(22,32'h03E00008); // JR through ra
        put_inst(23,32'h21080063); // SKIP register poison
        put_inst(24,32'h21080063); // SKIP register poison
        put_inst(25,32'h15000009); // BNE not taken
        put_inst(26,32'h05410001); // BGEZ taken after JR
        put_inst(27,32'h21080063); // SKIP register poison
        put_inst(28,32'h0810001E); // J after conditional branch
        put_inst(29,32'h21080063); // SKIP register poison
        put_inst(30,32'h3C0F0040); // JR loop upper
        put_inst(31,32'h35EF0084); // JR loop lower
        put_inst(32,32'h200E0002); // initialize JR loop
        put_inst(33,32'h21CEFFFF); // JR loop decrement
        put_inst(34,32'h11C00002); // BEQ exit JR loop
        put_inst(35,32'h01E00008); // JR backward loop
        put_inst(36,32'h21080063); // SKIP register poison
        put_inst(37,32'h08100027); // J forward to end
        put_inst(38,32'h21080063); // SKIP register poison
        put_inst(39,32'h08100027); // J self loop
        repeat (10) @(negedge clock);
        #1; reset = 0;
        @(posedge clock); #1;
        check_step(0,1,1'b0,1'b0,1'b1,1'b0,1'b0,5'd8,32'h00000000,6'd32,1'b0,32'h00000000,"initialize poison sentinel");
        check_step(1,2,1'b0,1'b0,1'b1,1'b0,1'b0,5'd9,32'h00400000,6'd32,1'b0,32'h00000000,"load JR target upper");
        check_step(2,3,1'b0,1'b0,1'b1,1'b0,1'b0,5'd9,32'h00400020,6'd37,1'b0,32'h00000000,"load JR target lower");
        check_step(3,6,1'b0,1'b1,1'b0,1'b0,1'b0,5'd16,32'h00000000,6'd58,1'b0,32'h00000000,"J forward skips writes");
        check_step(6,8,1'b0,1'b1,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,1'b0,32'h00000000,"JR forward through t1");
        check_step(8,9,1'b0,1'b0,1'b1,1'b0,1'b0,5'd10,32'h00000003,6'd32,1'b0,32'h00000000,"initialize direct jump loop");
        check_step(9,10,1'b0,1'b0,1'b1,1'b0,1'b0,5'd10,32'h00000002,6'd32,1'b0,32'h00000000,"direct jump loop decrement");
        check_step(10,11,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd60,1'b0,32'h00000000,"BEQ exit direct loop");
        check_step(11,9,1'b0,1'b1,1'b0,1'b0,1'b0,5'd16,32'h00000000,6'd58,1'b0,32'h00000000,"J backward loop");
        check_step(9,10,1'b0,1'b0,1'b1,1'b0,1'b0,5'd10,32'h00000001,6'd32,1'b0,32'h00000000,"direct jump loop decrement");
        check_step(10,11,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd60,1'b0,32'h00000000,"BEQ exit direct loop");
        check_step(11,9,1'b0,1'b1,1'b0,1'b0,1'b0,5'd16,32'h00000000,6'd58,1'b0,32'h00000000,"J backward loop");
        check_step(9,10,1'b0,1'b0,1'b1,1'b0,1'b0,5'd10,32'h00000000,6'd32,1'b0,32'h00000000,"direct jump loop decrement");
        check_step(10,13,1'b1,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd60,1'b0,32'h00000000,"BEQ exit direct loop");
        check_step(13,14,1'b0,1'b0,1'b1,1'b0,1'b0,5'd11,32'h10000000,6'd32,1'b0,32'h00000000,"data base");
        check_step(14,15,1'b0,1'b0,1'b1,1'b0,1'b0,5'd12,32'h00400000,6'd32,1'b0,32'h00000000,"memory target upper");
        check_step(15,16,1'b0,1'b0,1'b1,1'b0,1'b0,5'd12,32'h00400050,6'd37,1'b0,32'h00000000,"memory target lower");
        check_step(16,17,1'b0,1'b0,1'b0,1'b1,1'b0,5'd12,32'h00000000,6'd32,1'b1,32'h00400050,"SW jump target");
        check_step(17,18,1'b0,1'b0,1'b1,1'b0,1'b1,5'd13,32'h00400050,6'd32,1'b1,32'h00400050,"LW jump target");
        check_step(18,20,1'b0,1'b1,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,1'b1,32'h00400050,"JR immediately after LW");
        check_step(20,21,1'b0,1'b0,1'b1,1'b0,1'b0,5'd31,32'h00400000,6'd32,1'b1,32'h00400050,"ra upper");
        check_step(21,22,1'b0,1'b0,1'b1,1'b0,1'b0,5'd31,32'h00400064,6'd37,1'b1,32'h00400050,"ra lower");
        check_step(22,25,1'b0,1'b1,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,1'b1,32'h00400050,"JR through ra");
        check_step(25,26,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd61,1'b1,32'h00400050,"BNE not taken");
        check_step(26,28,1'b1,1'b0,1'b0,1'b0,1'b0,5'd1,32'h00000000,6'd57,1'b1,32'h00400050,"BGEZ taken after JR");
        check_step(28,30,1'b0,1'b1,1'b0,1'b0,1'b0,5'd16,32'h00000000,6'd58,1'b1,32'h00400050,"J after conditional branch");
        check_step(30,31,1'b0,1'b0,1'b1,1'b0,1'b0,5'd15,32'h00400000,6'd32,1'b1,32'h00400050,"JR loop upper");
        check_step(31,32,1'b0,1'b0,1'b1,1'b0,1'b0,5'd15,32'h00400084,6'd37,1'b1,32'h00400050,"JR loop lower");
        check_step(32,33,1'b0,1'b0,1'b1,1'b0,1'b0,5'd14,32'h00000002,6'd32,1'b1,32'h00400050,"initialize JR loop");
        check_step(33,34,1'b0,1'b0,1'b1,1'b0,1'b0,5'd14,32'h00000001,6'd32,1'b1,32'h00400050,"JR loop decrement");
        check_step(34,35,1'b0,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd60,1'b1,32'h00400050,"BEQ exit JR loop");
        check_step(35,33,1'b0,1'b1,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd59,1'b1,32'h00400050,"JR backward loop");
        check_step(33,34,1'b0,1'b0,1'b1,1'b0,1'b0,5'd14,32'h00000000,6'd32,1'b1,32'h00400050,"JR loop decrement");
        check_step(34,37,1'b1,1'b0,1'b0,1'b0,1'b0,5'd0,32'h00000000,6'd60,1'b1,32'h00400050,"BEQ exit JR loop");
        check_step(37,39,1'b0,1'b1,1'b0,1'b0,1'b0,5'd16,32'h00000000,6'd58,1'b1,32'h00400050,"J forward to end");
        check_step(39,39,1'b0,1'b1,1'b0,1'b0,1'b0,5'd16,32'h00000000,6'd58,1'b1,32'h00400050,"J self loop");
        // Final architectural state; poison instructions must never execute.
        if (dut.regfile.registers[8] !== 32'h00000000 ||
            dut.regfile.registers[9] !== 32'h00400020 ||
            dut.regfile.registers[10] !== 32'h00000000 ||
            dut.regfile.registers[11] !== 32'h10000000 ||
            dut.regfile.registers[12] !== 32'h00400050 ||
            dut.regfile.registers[13] !== 32'h00400050 ||
            dut.regfile.registers[14] !== 32'h00000000 ||
            dut.regfile.registers[15] !== 32'h00400084 ||
            dut.regfile.registers[31] !== 32'h00400064 ||
            memory_word(1'b0) !== 32'h00400050)
            $fatal(1,"Final architectural state incorrect");
        @(negedge clock); #1; reset = 1; #1;
        if (dut.jump_taken !== 1'b0) $fatal(1,"Jump not suppressed during reset");
        @(posedge clock); #1;
        if (dut.pc_current !== 32'h003FFFFC || dut.instruction !== 32'h0 ||
            dut.pc_next !== 32'h00400000)
            $fatal(1,"Reset during jump failed");
        @(negedge clock); #1; reset = 0;
        @(posedge clock); #1;
        if (dut.pc_current !== 32'h00400000 || dut.instruction !== expected_rom[0])
            $fatal(1,"Restart fetch failed");
        $display("Reset/restart and final state checks passed");
        $display("==========================================");
        $display("Total Tests : %0d",passed+failed);
        $display("Passed      : %0d",passed);
        $display("Failed      : %0d",failed);
        if (failed != 0 || passed != 36) $fatal(1,"JUMP TESTS FAILED");
        $display("ALL 36 BASIC JUMP CHECKS PASSED");
        $finish;
    end
    initial begin
        #10000;
        $fatal(1,"Testbench timeout");
    end
endmodule
