`timescale 1ns/1ps
module branch_equal_tb;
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
                {inst[7:0], inst[15:8], inst[23:16], inst[31:24]};
        end
    endtask
    function [31:0] seed_word;
        input dummy;
        begin
            seed_word = {dut.data_mem.data_seg.mem3[0],
                         dut.data_mem.data_seg.mem2[0],
                         dut.data_mem.data_seg.mem1[0],
                         dut.data_mem.data_seg.mem0[0]};
        end
    endfunction
    task check_step(input integer index, input integer next_index,
        input taken, input has_wb, input [31:0] wb, input string name);
        reg ok, is_branch, is_load, is_store;
        reg [31:0] inst, offset, old_a, old_b;
        reg [4:0] dest;
        begin
            inst = expected_rom[index];
            dest = inst[20:16];
            is_branch = (inst[31:26] == 6'd4 || inst[31:26] == 6'd5);
            is_load = inst[31:26] == 6'd35;
            is_store = inst[31:26] == 6'd43;
            offset = {{14{inst[15]}}, inst[15:0], 2'b00};
            old_a = dut.read_data1;
            old_b = dut.read_data2;
            ok = (dut.pc_current === address(index)) &&
                 (dut.instruction === inst) &&
                 (dut.pc_plus4 === address(index+1)) &&
                 (dut.pc_next === address(next_index)) &&
                 (dut.branch === taken) && (dut.branch_taken === taken) &&
                 (dut.jump === 1'b0) &&
                 (dut.reg_write === has_wb) &&
                 (dut.mem_read === is_load) && (dut.mem_write === is_store) &&
                 (dut.mem_to_reg === is_load);
            if (is_branch) begin
                ok = ok && (dut.alu_src === 1'b0) &&
                     (dut.alu_operand_b === old_b) &&
                     (dut.alu_func === (inst[31:26] == 6'd4 ? 6'b111100 : 6'b111101)) &&
                     (dut.imm_zero_ext === 1'b0) &&
                     (dut.lui_writeback === 1'b0) &&
                     (dut.branch_offset === offset) &&
                     (dut.branch_target === (address(index+1) + offset));
            end
            @(negedge clock); #1;
            if (has_wb)
                ok = ok && (dut.write_addr === dest) && (dut.write_data === wb);
            if (is_load || is_store)
                ok = ok && (dut.alu_result === 32'h10000000) && (dut.mem_size === 2'b11);
            if (is_load) ok = ok && (dut.memory_read_data === 32'h00000005);
            if (is_store) ok = ok && (dut.read_data2 === 32'h00000005);
            $display("%s PC=%08h INST=%08h A=%08h B=%08h taken=%b target=%08h next=%08h expected=%08h",
                name,dut.pc_current,dut.instruction,old_a,old_b,dut.branch_taken,
                dut.branch_target,dut.pc_next,address(next_index));
            @(posedge clock); #1;
            // The next instruction must match the selected address immediately.
            ok = ok && (dut.pc_current === address(next_index)) &&
                 (dut.instruction === expected_rom[next_index]);
            if (has_wb) ok = ok && (dut.regfile.registers[dest] === wb);
            if (is_load || is_store) ok = ok && (seed_word(1'b0) === 32'h00000005);
            ok = ok && (serial_wren === 1'b0) && (serial_rden === 1'b0);
            if (ok) begin passed = passed + 1; $display("PASS: %s",name); end
            else begin failed = failed + 1; $display("FAIL: %s",name); end
        end
    endtask
    initial begin
        $dumpfile("branch_equal_tb.vcd");
        $dumpvars(0,branch_equal_tb);
        #1;
        for (i=0; i<256; i=i+1) put_inst(i,32'h00000000);
        put_inst(0,32'h20080005); // A setup
        put_inst(1,32'h20090005); // Equal setup
        put_inst(2,32'h200AFFFF); // Negative setup
        put_inst(3,32'h200B0000); // Poison sentinel
        put_inst(4,32'h200C0000); // Loop counter
        put_inst(5,32'h200D0003); // Loop limit
        put_inst(6,32'h11090001); // BEQ equal forward
        put_inst(7,32'h200B0063); // SKIPPED register write
        put_inst(8,32'h110A0001); // BEQ unequal fallthrough
        put_inst(9,32'h216B0001); // Fallthrough after BEQ
        put_inst(10,32'h150A0001); // BNE unequal forward
        put_inst(11,32'h200B0063); // SKIPPED register write
        put_inst(12,32'h15090001); // BNE equal fallthrough
        put_inst(13,32'h216B0001); // Fallthrough after BNE
        put_inst(14,32'h10000000); // BEQ zero displacement
        put_inst(15,32'h14000001); // BNE zero registers not taken
        put_inst(16,32'h218C0001); // Loop increment
        put_inst(17,32'h158DFFFE); // BNE backward loop
        put_inst(18,32'h200E0002); // BEQ loop setup
        put_inst(19,32'h21CEFFFF); // Loop decrement
        put_inst(20,32'h11C00002); // BEQ loop exit
        put_inst(21,32'h1000FFFD); // BEQ backward
        put_inst(22,32'h200B0063); // SKIPPED register write
        put_inst(23,32'h114A0001); // BEQ negative equality
        put_inst(24,32'h200B0063); // SKIPPED register write
        put_inst(25,32'h15480001); // BNE negative vs positive
        put_inst(26,32'h200B0063); // SKIPPED register write
        put_inst(27,32'h3C0F1000); // Data base
        put_inst(28,32'hADE80000); // SW seed
        put_inst(29,32'h8DF00000); // LW immediately before BEQ
        put_inst(30,32'h12080001); // BEQ dependent on load
        put_inst(31,32'hADEA0000); // SKIPPED memory write
        put_inst(32,32'h8DF10000); // LW memory preservation
        put_inst(33,32'h16280001); // BNE dependent on load not taken
        put_inst(34,32'h216B0001); // Fallthrough marker
        put_inst(35,32'h14080001); // BNE zero vs nonzero
        put_inst(36,32'h200B0063); // SKIPPED register write
        put_inst(37,32'h20121234); // Completion marker
        put_inst(38,32'h1500FFFF); // BNE self branch minus one
        #198;
        if (dut.pc_current !== 32'h003FFFFC || dut.instruction !== 32'h0 ||
            dut.pc_next !== 32'h00400000)
            $fatal(1,"Initial reset/fetch state incorrect");
        #1; reset = 0;
        @(posedge clock); #1;
        check_step(0,1,1'b0,1'b1,32'h00000005,"A setup");
        check_step(1,2,1'b0,1'b1,32'h00000005,"Equal setup");
        check_step(2,3,1'b0,1'b1,32'hFFFFFFFF,"Negative setup");
        check_step(3,4,1'b0,1'b1,32'h00000000,"Poison sentinel");
        check_step(4,5,1'b0,1'b1,32'h00000000,"Loop counter");
        check_step(5,6,1'b0,1'b1,32'h00000003,"Loop limit");
        check_step(6,8,1'b1,1'b0,32'h00000000,"BEQ equal forward");
        check_step(8,9,1'b0,1'b0,32'h00000000,"BEQ unequal fallthrough");
        check_step(9,10,1'b0,1'b1,32'h00000001,"Fallthrough after BEQ");
        check_step(10,12,1'b1,1'b0,32'h00000000,"BNE unequal forward");
        check_step(12,13,1'b0,1'b0,32'h00000000,"BNE equal fallthrough");
        check_step(13,14,1'b0,1'b1,32'h00000002,"Fallthrough after BNE");
        check_step(14,15,1'b1,1'b0,32'h00000000,"BEQ zero displacement");
        check_step(15,16,1'b0,1'b0,32'h00000000,"BNE zero registers not taken");
        check_step(16,17,1'b0,1'b1,32'h00000001,"Loop increment");
        check_step(17,16,1'b1,1'b0,32'h00000000,"BNE backward loop");
        check_step(16,17,1'b0,1'b1,32'h00000002,"Loop increment");
        check_step(17,16,1'b1,1'b0,32'h00000000,"BNE backward loop");
        check_step(16,17,1'b0,1'b1,32'h00000003,"Loop increment");
        check_step(17,18,1'b0,1'b0,32'h00000000,"BNE backward loop");
        check_step(18,19,1'b0,1'b1,32'h00000002,"BEQ loop setup");
        check_step(19,20,1'b0,1'b1,32'h00000001,"Loop decrement");
        check_step(20,21,1'b0,1'b0,32'h00000000,"BEQ loop exit");
        check_step(21,19,1'b1,1'b0,32'h00000000,"BEQ backward");
        check_step(19,20,1'b0,1'b1,32'h00000000,"Loop decrement");
        check_step(20,23,1'b1,1'b0,32'h00000000,"BEQ loop exit");
        check_step(23,25,1'b1,1'b0,32'h00000000,"BEQ negative equality");
        check_step(25,27,1'b1,1'b0,32'h00000000,"BNE negative vs positive");
        check_step(27,28,1'b0,1'b1,32'h10000000,"Data base");
        check_step(28,29,1'b0,1'b0,32'h00000000,"SW seed");
        check_step(29,30,1'b0,1'b1,32'h00000005,"LW immediately before BEQ");
        check_step(30,32,1'b1,1'b0,32'h00000000,"BEQ dependent on load");
        check_step(32,33,1'b0,1'b1,32'h00000005,"LW memory preservation");
        check_step(33,34,1'b0,1'b0,32'h00000000,"BNE dependent on load not taken");
        check_step(34,35,1'b0,1'b1,32'h00000003,"Fallthrough marker");
        check_step(35,37,1'b1,1'b0,32'h00000000,"BNE zero vs nonzero");
        check_step(37,38,1'b0,1'b1,32'h00001234,"Completion marker");
        check_step(38,38,1'b1,1'b0,32'h00000000,"BNE self branch minus one");
        // Final architectural sentinels catch unintended branch-delay effects.
        if (dut.regfile.registers[11] !== 32'd3 ||
            dut.regfile.registers[12] !== 32'd3 ||
            dut.regfile.registers[14] !== 32'd0 ||
            dut.regfile.registers[18] !== 32'h00001234 ||
            seed_word(1'b0) !== 32'd5)
            $fatal(1,"Final architectural state incorrect");
        // Reset while the self-branch is active; reset must win.
        @(negedge clock); #1; reset = 1;
        @(posedge clock); #1;
        if (dut.pc_current !== 32'h003FFFFC || dut.instruction !== 32'h0 ||
            dut.branch_taken !== 1'b0 || dut.pc_next !== 32'h00400000)
            $fatal(1,"Reset during taken branch failed");
        @(negedge clock); #1; reset = 0;
        @(posedge clock); #1;
        if (dut.pc_current !== 32'h00400000 || dut.instruction !== expected_rom[0])
            $fatal(1,"Restart fetch failed");
        $display("Reset/restart and final state checks passed");
        $display("==========================================");
        $display("Total Tests : %0d",passed+failed);
        $display("Passed      : %0d",passed);
        $display("Failed      : %0d",failed);
        if (failed != 0 || passed != 38) $fatal(1,"BRANCH EQUALITY TESTS FAILED");
        $display("ALL 38 BRANCH EQUALITY CHECKS PASSED");
        $finish;
    end
    initial begin
        #10000;
        $fatal(1,"Testbench timeout");
    end
endmodule
