`timescale 1ns/1ps
module branch_signed_tb;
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
        input taken, input has_wb, input [31:0] wb,
        input [5:0] func, input [31:0] expected_a,
        input [31:0] expected_mem, input string name);
        reg ok, is_branch, is_load, is_store;
        reg [31:0] inst, offset;
        reg [4:0] dest;
        begin
            inst = expected_rom[index];
            dest = inst[20:16];
            is_branch = func[5:3] == 3'b111;
            is_load = inst[31:26] == 6'd35;
            is_store = inst[31:26] == 6'd43;
            offset = {{14{inst[15]}},inst[15:0],2'b00};
            ok = (dut.pc_current === address(index)) &&
                 (dut.instruction === inst) &&
                 (dut.pc_plus4 === address(index+1)) &&
                 (dut.pc_next === address(next_index)) &&
                 (dut.branch === taken) && (dut.branch_taken === taken) &&
                 (dut.jump === 1'b0) && (dut.alu_func === func) &&
                 (dut.read_data1 === expected_a) &&
                 (dut.reg_write === has_wb) &&
                 (dut.mem_read === is_load) && (dut.mem_write === is_store) &&
                 (dut.mem_to_reg === is_load);
            if (is_branch) begin
                ok = ok && (dut.alu_src === 1'b0) &&
                     (dut.imm_zero_ext === 1'b0) &&
                     (dut.lui_writeback === 1'b0) &&
                     (dut.branch_offset === offset) &&
                     (dut.branch_target === (address(index+1) + offset));
            end
            @(negedge clock); #1;
            if (has_wb)
                ok = ok && (dut.write_addr === dest) && (dut.write_data === wb);
            if (is_load || is_store)
                ok = ok && (dut.alu_result === 32'h10000000) &&
                     (dut.mem_size === 2'b11);
            if (is_load) ok = ok && (dut.memory_read_data === expected_mem);
            $display("%s PC=%08h INST=%08h A=%08h taken=%b target=%08h next=%08h expected=%08h",
                name,dut.pc_current,dut.instruction,dut.read_data1,dut.branch_taken,
                dut.branch_target,dut.pc_next,address(next_index));
            @(posedge clock); #1;
            ok = ok && (dut.pc_current === address(next_index)) &&
                 (dut.instruction === expected_rom[next_index]);
            if (has_wb) ok = ok && (dut.regfile.registers[dest] === wb);
            if (is_load || is_store) ok = ok && (seed_word(1'b0) === expected_mem);
            ok = ok && (serial_wren === 1'b0) && (serial_rden === 1'b0);
            if (ok) begin passed = passed + 1; $display("PASS: %s",name); end
            else begin failed = failed + 1; $display("FAIL: %s",name); end
        end
    endtask
    initial begin
        $dumpfile("branch_signed_tb.vcd");
        $dumpvars(0,branch_signed_tb);
        #1;
        for (i=0; i<256; i=i+1) put_inst(i,32'h00000000);
        put_inst(0,32'h2008FFFF); // negative -1
        put_inst(1,32'h20090001); // positive +1
        put_inst(2,32'h3C0A8000); // minimum signed
        put_inst(3,32'h3C0B7FFF); // maximum signed upper
        put_inst(4,32'h356BFFFF); // maximum signed lower
        put_inst(5,32'h200C0000); // fallthrough counter
        put_inst(6,32'h200D0000); // poison sentinel
        put_inst(7,32'h05000001); // BLTZ negative
        put_inst(8,32'h218C0001); // fallthrough BLTZ negative
        put_inst(9,32'h04000001); // BLTZ zero
        put_inst(10,32'h218C0001); // fallthrough BLTZ zero
        put_inst(11,32'h05200001); // BLTZ positive
        put_inst(12,32'h218C0001); // fallthrough BLTZ positive
        put_inst(13,32'h05400001); // BLTZ minimum signed
        put_inst(14,32'h218C0001); // fallthrough BLTZ minimum signed
        put_inst(15,32'h05600001); // BLTZ maximum signed
        put_inst(16,32'h218C0001); // fallthrough BLTZ maximum signed
        put_inst(17,32'h05010001); // BGEZ negative
        put_inst(18,32'h218C0001); // fallthrough BGEZ negative
        put_inst(19,32'h04010001); // BGEZ zero
        put_inst(20,32'h218C0001); // fallthrough BGEZ zero
        put_inst(21,32'h05210001); // BGEZ positive
        put_inst(22,32'h218C0001); // fallthrough BGEZ positive
        put_inst(23,32'h05410001); // BGEZ minimum signed
        put_inst(24,32'h218C0001); // fallthrough BGEZ minimum signed
        put_inst(25,32'h05610001); // BGEZ maximum signed
        put_inst(26,32'h218C0001); // fallthrough BGEZ maximum signed
        put_inst(27,32'h19000001); // BLEZ negative
        put_inst(28,32'h218C0001); // fallthrough BLEZ negative
        put_inst(29,32'h18000001); // BLEZ zero
        put_inst(30,32'h218C0001); // fallthrough BLEZ zero
        put_inst(31,32'h19200001); // BLEZ positive
        put_inst(32,32'h218C0001); // fallthrough BLEZ positive
        put_inst(33,32'h19400001); // BLEZ minimum signed
        put_inst(34,32'h218C0001); // fallthrough BLEZ minimum signed
        put_inst(35,32'h19600001); // BLEZ maximum signed
        put_inst(36,32'h218C0001); // fallthrough BLEZ maximum signed
        put_inst(37,32'h1D000001); // BGTZ negative
        put_inst(38,32'h218C0001); // fallthrough BGTZ negative
        put_inst(39,32'h1C000001); // BGTZ zero
        put_inst(40,32'h218C0001); // fallthrough BGTZ zero
        put_inst(41,32'h1D200001); // BGTZ positive
        put_inst(42,32'h218C0001); // fallthrough BGTZ positive
        put_inst(43,32'h1D400001); // BGTZ minimum signed
        put_inst(44,32'h218C0001); // fallthrough BGTZ minimum signed
        put_inst(45,32'h1D600001); // BGTZ maximum signed
        put_inst(46,32'h218C0001); // fallthrough BGTZ maximum signed
        put_inst(47,32'h05000001); // BLTZ skip poison register
        put_inst(48,32'h200D0063); // POISON
        put_inst(49,32'h3C0E1000); // data base
        put_inst(50,32'hADC80000); // store -1
        put_inst(51,32'h8DCF0000); // load -1
        put_inst(52,32'h05E00001); // BLTZ immediately after LW
        put_inst(53,32'hADC90000); // POISON store
        put_inst(54,32'h8DD00000); // read preserved memory
        put_inst(55,32'h2011FFFD); // negative loop initial
        put_inst(56,32'h22310001); // negative loop increment
        put_inst(57,32'h0620FFFE); // BLTZ backward loop
        put_inst(58,32'h20120003); // positive loop initial
        put_inst(59,32'h2252FFFF); // positive loop decrement
        put_inst(60,32'h1E40FFFE); // BGTZ backward loop
        put_inst(61,32'h20130001); // nonnegative loop initial
        put_inst(62,32'h2273FFFF); // nonnegative loop decrement
        put_inst(63,32'h0661FFFE); // BGEZ backward loop
        put_inst(64,32'h2014FFFF); // nonpositive loop initial
        put_inst(65,32'h22940001); // nonpositive loop increment
        put_inst(66,32'h1A80FFFE); // BLEZ backward loop
        put_inst(67,32'h04010000); // BGEZ zero displacement
        put_inst(68,32'h1C00FFFF); // BGTZ zero not taken backward
        put_inst(69,32'h05020001); // unsupported REGIMM rt=2
        put_inst(70,32'h19010001); // unsupported BLEZ rt=1
        put_inst(71,32'h1D210001); // unsupported BGTZ rt=1
        put_inst(72,32'h20151234); // completion marker
        put_inst(73,32'h0401FFFF); // BGEZ self branch
        #198;
        if (dut.pc_current !== 32'h003FFFFC || dut.instruction !== 32'h0 ||
            dut.pc_next !== 32'h00400000) $fatal(1,"Initial reset/fetch state incorrect");
        #1; reset = 0;
        @(posedge clock); #1;
        check_step(0,1,1'b0,1'b1,32'hFFFFFFFF,6'd32,32'h00000000,32'h00000000,"negative -1");
        check_step(1,2,1'b0,1'b1,32'h00000001,6'd32,32'h00000000,32'h00000000,"positive +1");
        check_step(2,3,1'b0,1'b1,32'h80000000,6'd32,32'h00000000,32'h00000000,"minimum signed");
        check_step(3,4,1'b0,1'b1,32'h7FFF0000,6'd32,32'h00000000,32'h00000000,"maximum signed upper");
        check_step(4,5,1'b0,1'b1,32'h7FFFFFFF,6'd37,32'h7FFF0000,32'h00000000,"maximum signed lower");
        check_step(5,6,1'b0,1'b1,32'h00000000,6'd32,32'h00000000,32'h00000000,"fallthrough counter");
        check_step(6,7,1'b0,1'b1,32'h00000000,6'd32,32'h00000000,32'h00000000,"poison sentinel");
        check_step(7,9,1'b1,1'b0,32'h00000000,6'd56,32'hFFFFFFFF,32'h00000000,"BLTZ negative");
        check_step(9,10,1'b0,1'b0,32'h00000000,6'd56,32'h00000000,32'h00000000,"BLTZ zero");
        check_step(10,11,1'b0,1'b1,32'h00000001,6'd32,32'h00000000,32'h00000000,"fallthrough BLTZ zero");
        check_step(11,12,1'b0,1'b0,32'h00000000,6'd56,32'h00000001,32'h00000000,"BLTZ positive");
        check_step(12,13,1'b0,1'b1,32'h00000002,6'd32,32'h00000001,32'h00000000,"fallthrough BLTZ positive");
        check_step(13,15,1'b1,1'b0,32'h00000000,6'd56,32'h80000000,32'h00000000,"BLTZ minimum signed");
        check_step(15,16,1'b0,1'b0,32'h00000000,6'd56,32'h7FFFFFFF,32'h00000000,"BLTZ maximum signed");
        check_step(16,17,1'b0,1'b1,32'h00000003,6'd32,32'h00000002,32'h00000000,"fallthrough BLTZ maximum signed");
        check_step(17,18,1'b0,1'b0,32'h00000000,6'd57,32'hFFFFFFFF,32'h00000000,"BGEZ negative");
        check_step(18,19,1'b0,1'b1,32'h00000004,6'd32,32'h00000003,32'h00000000,"fallthrough BGEZ negative");
        check_step(19,21,1'b1,1'b0,32'h00000000,6'd57,32'h00000000,32'h00000000,"BGEZ zero");
        check_step(21,23,1'b1,1'b0,32'h00000000,6'd57,32'h00000001,32'h00000000,"BGEZ positive");
        check_step(23,24,1'b0,1'b0,32'h00000000,6'd57,32'h80000000,32'h00000000,"BGEZ minimum signed");
        check_step(24,25,1'b0,1'b1,32'h00000005,6'd32,32'h00000004,32'h00000000,"fallthrough BGEZ minimum signed");
        check_step(25,27,1'b1,1'b0,32'h00000000,6'd57,32'h7FFFFFFF,32'h00000000,"BGEZ maximum signed");
        check_step(27,29,1'b1,1'b0,32'h00000000,6'd62,32'hFFFFFFFF,32'h00000000,"BLEZ negative");
        check_step(29,31,1'b1,1'b0,32'h00000000,6'd62,32'h00000000,32'h00000000,"BLEZ zero");
        check_step(31,32,1'b0,1'b0,32'h00000000,6'd62,32'h00000001,32'h00000000,"BLEZ positive");
        check_step(32,33,1'b0,1'b1,32'h00000006,6'd32,32'h00000005,32'h00000000,"fallthrough BLEZ positive");
        check_step(33,35,1'b1,1'b0,32'h00000000,6'd62,32'h80000000,32'h00000000,"BLEZ minimum signed");
        check_step(35,36,1'b0,1'b0,32'h00000000,6'd62,32'h7FFFFFFF,32'h00000000,"BLEZ maximum signed");
        check_step(36,37,1'b0,1'b1,32'h00000007,6'd32,32'h00000006,32'h00000000,"fallthrough BLEZ maximum signed");
        check_step(37,38,1'b0,1'b0,32'h00000000,6'd63,32'hFFFFFFFF,32'h00000000,"BGTZ negative");
        check_step(38,39,1'b0,1'b1,32'h00000008,6'd32,32'h00000007,32'h00000000,"fallthrough BGTZ negative");
        check_step(39,40,1'b0,1'b0,32'h00000000,6'd63,32'h00000000,32'h00000000,"BGTZ zero");
        check_step(40,41,1'b0,1'b1,32'h00000009,6'd32,32'h00000008,32'h00000000,"fallthrough BGTZ zero");
        check_step(41,43,1'b1,1'b0,32'h00000000,6'd63,32'h00000001,32'h00000000,"BGTZ positive");
        check_step(43,44,1'b0,1'b0,32'h00000000,6'd63,32'h80000000,32'h00000000,"BGTZ minimum signed");
        check_step(44,45,1'b0,1'b1,32'h0000000A,6'd32,32'h00000009,32'h00000000,"fallthrough BGTZ minimum signed");
        check_step(45,47,1'b1,1'b0,32'h00000000,6'd63,32'h7FFFFFFF,32'h00000000,"BGTZ maximum signed");
        check_step(47,49,1'b1,1'b0,32'h00000000,6'd56,32'hFFFFFFFF,32'h00000000,"BLTZ skip poison register");
        check_step(49,50,1'b0,1'b1,32'h10000000,6'd32,32'h00000000,32'h00000000,"data base");
        check_step(50,51,1'b0,1'b0,32'h00000000,6'd32,32'h10000000,32'hFFFFFFFF,"store -1");
        check_step(51,52,1'b0,1'b1,32'hFFFFFFFF,6'd32,32'h10000000,32'hFFFFFFFF,"load -1");
        check_step(52,54,1'b1,1'b0,32'h00000000,6'd56,32'hFFFFFFFF,32'hFFFFFFFF,"BLTZ immediately after LW");
        check_step(54,55,1'b0,1'b1,32'hFFFFFFFF,6'd32,32'h10000000,32'hFFFFFFFF,"read preserved memory");
        check_step(55,56,1'b0,1'b1,32'hFFFFFFFD,6'd32,32'h00000000,32'hFFFFFFFF,"negative loop initial");
        check_step(56,57,1'b0,1'b1,32'hFFFFFFFE,6'd32,32'hFFFFFFFD,32'hFFFFFFFF,"negative loop increment");
        check_step(57,56,1'b1,1'b0,32'h00000000,6'd56,32'hFFFFFFFE,32'hFFFFFFFF,"BLTZ backward loop");
        check_step(56,57,1'b0,1'b1,32'hFFFFFFFF,6'd32,32'hFFFFFFFE,32'hFFFFFFFF,"negative loop increment");
        check_step(57,56,1'b1,1'b0,32'h00000000,6'd56,32'hFFFFFFFF,32'hFFFFFFFF,"BLTZ backward loop");
        check_step(56,57,1'b0,1'b1,32'h00000000,6'd32,32'hFFFFFFFF,32'hFFFFFFFF,"negative loop increment");
        check_step(57,58,1'b0,1'b0,32'h00000000,6'd56,32'h00000000,32'hFFFFFFFF,"BLTZ backward loop");
        check_step(58,59,1'b0,1'b1,32'h00000003,6'd32,32'h00000000,32'hFFFFFFFF,"positive loop initial");
        check_step(59,60,1'b0,1'b1,32'h00000002,6'd32,32'h00000003,32'hFFFFFFFF,"positive loop decrement");
        check_step(60,59,1'b1,1'b0,32'h00000000,6'd63,32'h00000002,32'hFFFFFFFF,"BGTZ backward loop");
        check_step(59,60,1'b0,1'b1,32'h00000001,6'd32,32'h00000002,32'hFFFFFFFF,"positive loop decrement");
        check_step(60,59,1'b1,1'b0,32'h00000000,6'd63,32'h00000001,32'hFFFFFFFF,"BGTZ backward loop");
        check_step(59,60,1'b0,1'b1,32'h00000000,6'd32,32'h00000001,32'hFFFFFFFF,"positive loop decrement");
        check_step(60,61,1'b0,1'b0,32'h00000000,6'd63,32'h00000000,32'hFFFFFFFF,"BGTZ backward loop");
        check_step(61,62,1'b0,1'b1,32'h00000001,6'd32,32'h00000000,32'hFFFFFFFF,"nonnegative loop initial");
        check_step(62,63,1'b0,1'b1,32'h00000000,6'd32,32'h00000001,32'hFFFFFFFF,"nonnegative loop decrement");
        check_step(63,62,1'b1,1'b0,32'h00000000,6'd57,32'h00000000,32'hFFFFFFFF,"BGEZ backward loop");
        check_step(62,63,1'b0,1'b1,32'hFFFFFFFF,6'd32,32'h00000000,32'hFFFFFFFF,"nonnegative loop decrement");
        check_step(63,64,1'b0,1'b0,32'h00000000,6'd57,32'hFFFFFFFF,32'hFFFFFFFF,"BGEZ backward loop");
        check_step(64,65,1'b0,1'b1,32'hFFFFFFFF,6'd32,32'h00000000,32'hFFFFFFFF,"nonpositive loop initial");
        check_step(65,66,1'b0,1'b1,32'h00000000,6'd32,32'hFFFFFFFF,32'hFFFFFFFF,"nonpositive loop increment");
        check_step(66,65,1'b1,1'b0,32'h00000000,6'd62,32'h00000000,32'hFFFFFFFF,"BLEZ backward loop");
        check_step(65,66,1'b0,1'b1,32'h00000001,6'd32,32'h00000000,32'hFFFFFFFF,"nonpositive loop increment");
        check_step(66,67,1'b0,1'b0,32'h00000000,6'd62,32'h00000001,32'hFFFFFFFF,"BLEZ backward loop");
        check_step(67,68,1'b1,1'b0,32'h00000000,6'd57,32'h00000000,32'hFFFFFFFF,"BGEZ zero displacement");
        check_step(68,69,1'b0,1'b0,32'h00000000,6'd63,32'h00000000,32'hFFFFFFFF,"BGTZ zero not taken backward");
        check_step(69,70,1'b0,1'b0,32'h00000000,6'd32,32'hFFFFFFFF,32'hFFFFFFFF,"unsupported REGIMM rt=2");
        check_step(70,71,1'b0,1'b0,32'h00000000,6'd32,32'hFFFFFFFF,32'hFFFFFFFF,"unsupported BLEZ rt=1");
        check_step(71,72,1'b0,1'b0,32'h00000000,6'd32,32'h00000001,32'hFFFFFFFF,"unsupported BGTZ rt=1");
        check_step(72,73,1'b0,1'b1,32'h00001234,6'd32,32'h00000000,32'hFFFFFFFF,"completion marker");
        check_step(73,73,1'b1,1'b0,32'h00000000,6'd57,32'h00000000,32'hFFFFFFFF,"BGEZ self branch");
        // Final architectural state and reset/restart checks.
        if (dut.regfile.registers[8] !== 32'hFFFFFFFF ||
            dut.regfile.registers[9] !== 32'h00000001 ||
            dut.regfile.registers[10] !== 32'h80000000 ||
            dut.regfile.registers[11] !== 32'h7FFFFFFF ||
            dut.regfile.registers[12] !== 32'h0000000A ||
            dut.regfile.registers[13] !== 32'h00000000 ||
            dut.regfile.registers[14] !== 32'h10000000 ||
            dut.regfile.registers[15] !== 32'hFFFFFFFF ||
            dut.regfile.registers[16] !== 32'hFFFFFFFF ||
            dut.regfile.registers[17] !== 32'h00000000 ||
            dut.regfile.registers[18] !== 32'h00000000 ||
            dut.regfile.registers[19] !== 32'hFFFFFFFF ||
            dut.regfile.registers[20] !== 32'h00000001 ||
            dut.regfile.registers[21] !== 32'h00001234 ||
            seed_word(1'b0) !== 32'hFFFFFFFF)
            $fatal(1,"Final architectural state incorrect");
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
        if (failed != 0 || passed != 74) $fatal(1,"SIGNED BRANCH TESTS FAILED");
        $display("ALL 74 SIGNED BRANCH CHECKS PASSED");
        $finish;
    end
    initial begin
        #10000;
        $fatal(1,"Testbench timeout");
    end
endmodule
