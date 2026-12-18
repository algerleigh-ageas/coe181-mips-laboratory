`timescale 1ns/1ps
module load_size_tb;
    reg clock = 0;
    reg reset = 1;
    wire [7:0] serial_out;
    wire serial_rden, serial_wren;
    integer i, passed = 0, failed = 0;
    always #10 clock = ~clock;
    processor dut (
        .clock(clock), .reset(reset), .serial_in(8'b0),
        .serial_valid_in(1'b0), .serial_ready_in(1'b1),
        .serial_out(serial_out), .serial_rden_out(serial_rden),
        .serial_wren_out(serial_wren)
    );

    task put_inst(input integer index, input [31:0] inst);
        dut.instruction_memory.rom[index] =
            {inst[7:0], inst[15:8], inst[23:16], inst[31:24]};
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

    // kind: 0 = setup / arithmetic, 1 = store, 2 = load.
    // value = expected writeback for kind 0/2, store operand for kind 1.
    // raw = expected aligned memory word (after store, unchanged for load).
    task check_step(
        input integer index, input [31:0] inst,
        input integer kind, input [1:0] size, input uns,
        input [31:0] addr, input [31:0] value,
        input [31:0] raw, input [4:0] dest, input string name
    );
        reg ok;
        begin
            // Enter after rising-edge fetch and settling, before memory read.
            ok = (dut.pc_current === (32'h00400000 + 4*index)) &&
                 (dut.pc_next === (32'h00400004 + 4*index)) &&
                 (dut.instruction === inst) &&
                 (dut.mem_size === size) && (dut.load_unsigned === uns) &&
                 (dut.mem_write === (kind == 1)) &&
                 (dut.mem_read === (kind == 2)) &&
                 (dut.reg_write === (kind != 1)) &&
                 (dut.mem_to_reg === (kind == 2)) &&
                 (dut.branch === 1'b0) && (dut.jump === 1'b0) &&
                 (dut.reg_dst === 1'b0) && (dut.alu_src === 1'b1);
            if (kind != 0) begin
                ok = ok && (dut.alu_result === addr) &&
                     (dut.alu_func === 6'b100000) &&
                     (dut.imm_zero_ext === 1'b0) &&
                     (dut.lui_writeback === 1'b0);
            end
            if (kind == 1)
                ok = ok && (dut.read_data2 === value);
            else
                ok = ok && (dut.write_addr === dest);

            // Falling edge loads the raw word; allow combinational settling.
            @(negedge clock); #1;
            if (kind != 1)
                ok = ok && (dut.write_data === value);
            if (kind == 2)
                ok = ok && (dut.memory_read_data === raw) &&
                     (dut.load_data === value);
            $display("%s PC=%08h INST=%08h size=%b unsigned=%b address=%08h raw=%08h load=%08h WB=%08h",
                name, dut.pc_current, dut.instruction, dut.mem_size,
                dut.load_unsigned, dut.alu_result, dut.memory_read_data,
                dut.load_data, dut.write_data);

            @(posedge clock); #1;
            if (kind == 1) begin
                ok = ok && (stored_word(addr) === raw);
                $display("  memory=%08h expected=%08h", stored_word(addr), raw);
            end else if (dest != 0) begin
                ok = ok && (dut.regfile.registers[dest] === value);
                $display("  R%0d=%08h expected=%08h", dest, dut.regfile.registers[dest], value);
            end else begin
                // Physical R0 is uninitialized; writes must not change it.
                ok = ok && (dut.regfile.registers[0] === 32'hxxxxxxxx);
                $display("  R0 write suppressed; expected WB=%08h", value);
            end
            if (kind == 2)
                ok = ok && (stored_word(addr) === raw);
            ok = ok && (serial_wren === 1'b0) && (serial_rden === 1'b0);
            if (ok) begin passed = passed + 1; $display("PASS: %s", name); end
            else begin failed = failed + 1; $display("FAIL: %s", name); end
        end
    endtask

    initial begin
        $dumpfile("load_size_tb.vcd");
        $dumpvars(0, load_size_tb);
        // Overwrite the simulation ROM only; no instructor file is edited.
        #1;
        for (i=0; i<256; i=i+1) put_inst(i, 32'h00000000);
        put_inst(0, 32'h3C081000); // Data base
        put_inst(1, 32'h3C098000); // Seed word upper
        put_inst(2, 32'h3529FF78); // Seed word lower
        put_inst(3, 32'hAD090000); // SW seed word
        put_inst(4, 32'h3C0A7F01); // Adjacent word upper
        put_inst(5, 32'h354A8000); // Adjacent word lower
        put_inst(6, 32'hAD0A0004); // SW adjacent word
        put_inst(7, 32'h810B0000); // LB offset 0
        put_inst(8, 32'h910C0000); // LBU offset 0
        put_inst(9, 32'h810B0001); // LB offset 1
        put_inst(10, 32'h910C0001); // LBU offset 1
        put_inst(11, 32'h810B0002); // LB offset 2
        put_inst(12, 32'h910C0002); // LBU offset 2
        put_inst(13, 32'h810B0003); // LB offset 3
        put_inst(14, 32'h910C0003); // LBU offset 3
        put_inst(15, 32'h850D0000); // LH offset 0
        put_inst(16, 32'h950E0000); // LHU offset 0
        put_inst(17, 32'h850D0002); // LH offset 2
        put_inst(18, 32'h950E0002); // LHU offset 2
        put_inst(19, 32'h850D0004); // LH offset 4
        put_inst(20, 32'h950E0004); // LHU offset 4
        put_inst(21, 32'h850D0006); // LH offset 6
        put_inst(22, 32'h950E0006); // LHU offset 6
        put_inst(23, 32'h810B0005); // LB adjacent 80 boundary
        put_inst(24, 32'h810B0007); // LB adjacent 7F boundary
        put_inst(25, 32'h8D0F0000); // LW seed regression
        put_inst(26, 32'h8D0F0004); // LW adjacent regression
        put_inst(27, 32'h25100004); // Base plus 4
        put_inst(28, 32'h8211FFFF); // LB negative address offset
        put_inst(29, 32'h9612FFFE); // LHU negative address offset
        put_inst(30, 32'h81130001); // Load-use setup
        put_inst(31, 32'h22740002); // Immediate use of loaded register
        put_inst(32, 32'h91000003); // LBU targeting architectural zero
        put_inst(33, 32'h20150001); // Read zero after LBU
        put_inst(34, 32'h91160000); // Load before dependent store
        put_inst(35, 32'hA1160005); // Dependent SB into adjacent word
        put_inst(36, 32'h8D170004); // LW after dependent SB
        put_inst(37, 32'hA5090004); // SH low half into adjacent word
        put_inst(38, 32'h85180004); // LH after SH
        put_inst(39, 32'h95190004); // LHU after SH
        put_inst(40, 32'h8D170000); // Original word preserved
        put_inst(41, 32'h3C1A7FFF); // Stack base upper
        put_inst(42, 32'h375AF000); // Stack base lower
        put_inst(43, 32'hAF4A0000); // Stack SW seed
        put_inst(44, 32'h875B0000); // Stack LH signed
        put_inst(45, 32'h975B0002); // Stack LHU positive
        put_inst(46, 32'h935C0001); // Stack LBU
        put_inst(47, 32'h835C0003); // Stack LB
        put_inst(48, 32'hA75B0000); // Stack SH positive
        put_inst(49, 32'h875D0000); // LH positive low half
        put_inst(50, 32'h975D0000); // LHU positive low half
        put_inst(51, 32'h8F5E0000); // Stack LW regression
        put_inst(52, 32'h9210FFFF); // Load destination equals base
        put_inst(53, 32'h261F0001); // Dependent ADDIU after load
        #199; reset = 0;
        @(posedge clock); #1;
        check_step(0, 32'h3C081000, 0, 2'b11, 1'b0, 32'h00000000, 32'h10000000, 32'h00000000, 5'd8, "Data base");
        check_step(1, 32'h3C098000, 0, 2'b11, 1'b0, 32'h00000000, 32'h80000000, 32'h00000000, 5'd9, "Seed word upper");
        check_step(2, 32'h3529FF78, 0, 2'b11, 1'b0, 32'h00000000, 32'h8000FF78, 32'h00000000, 5'd9, "Seed word lower");
        check_step(3, 32'hAD090000, 1, 2'b11, 1'b0, 32'h10000000, 32'h8000FF78, 32'h8000FF78, 5'd9, "SW seed word");
        check_step(4, 32'h3C0A7F01, 0, 2'b11, 1'b0, 32'h00000000, 32'h7F010000, 32'h00000000, 5'd10, "Adjacent word upper");
        check_step(5, 32'h354A8000, 0, 2'b11, 1'b0, 32'h00000000, 32'h7F018000, 32'h00000000, 5'd10, "Adjacent word lower");
        check_step(6, 32'hAD0A0004, 1, 2'b11, 1'b0, 32'h10000004, 32'h7F018000, 32'h7F018000, 5'd10, "SW adjacent word");
        check_step(7, 32'h810B0000, 2, 2'b00, 1'b0, 32'h10000000, 32'h00000078, 32'h8000FF78, 5'd11, "LB offset 0");
        check_step(8, 32'h910C0000, 2, 2'b00, 1'b1, 32'h10000000, 32'h00000078, 32'h8000FF78, 5'd12, "LBU offset 0");
        check_step(9, 32'h810B0001, 2, 2'b00, 1'b0, 32'h10000001, 32'hFFFFFFFF, 32'h8000FF78, 5'd11, "LB offset 1");
        check_step(10, 32'h910C0001, 2, 2'b00, 1'b1, 32'h10000001, 32'h000000FF, 32'h8000FF78, 5'd12, "LBU offset 1");
        check_step(11, 32'h810B0002, 2, 2'b00, 1'b0, 32'h10000002, 32'h00000000, 32'h8000FF78, 5'd11, "LB offset 2");
        check_step(12, 32'h910C0002, 2, 2'b00, 1'b1, 32'h10000002, 32'h00000000, 32'h8000FF78, 5'd12, "LBU offset 2");
        check_step(13, 32'h810B0003, 2, 2'b00, 1'b0, 32'h10000003, 32'hFFFFFF80, 32'h8000FF78, 5'd11, "LB offset 3");
        check_step(14, 32'h910C0003, 2, 2'b00, 1'b1, 32'h10000003, 32'h00000080, 32'h8000FF78, 5'd12, "LBU offset 3");
        check_step(15, 32'h850D0000, 2, 2'b01, 1'b0, 32'h10000000, 32'hFFFFFF78, 32'h8000FF78, 5'd13, "LH offset 0");
        check_step(16, 32'h950E0000, 2, 2'b01, 1'b1, 32'h10000000, 32'h0000FF78, 32'h8000FF78, 5'd14, "LHU offset 0");
        check_step(17, 32'h850D0002, 2, 2'b01, 1'b0, 32'h10000002, 32'hFFFF8000, 32'h8000FF78, 5'd13, "LH offset 2");
        check_step(18, 32'h950E0002, 2, 2'b01, 1'b1, 32'h10000002, 32'h00008000, 32'h8000FF78, 5'd14, "LHU offset 2");
        check_step(19, 32'h850D0004, 2, 2'b01, 1'b0, 32'h10000004, 32'hFFFF8000, 32'h7F018000, 5'd13, "LH offset 4");
        check_step(20, 32'h950E0004, 2, 2'b01, 1'b1, 32'h10000004, 32'h00008000, 32'h7F018000, 5'd14, "LHU offset 4");
        check_step(21, 32'h850D0006, 2, 2'b01, 1'b0, 32'h10000006, 32'h00007F01, 32'h7F018000, 5'd13, "LH offset 6");
        check_step(22, 32'h950E0006, 2, 2'b01, 1'b1, 32'h10000006, 32'h00007F01, 32'h7F018000, 5'd14, "LHU offset 6");
        check_step(23, 32'h810B0005, 2, 2'b00, 1'b0, 32'h10000005, 32'hFFFFFF80, 32'h7F018000, 5'd11, "LB adjacent 80 boundary");
        check_step(24, 32'h810B0007, 2, 2'b00, 1'b0, 32'h10000007, 32'h0000007F, 32'h7F018000, 5'd11, "LB adjacent 7F boundary");
        check_step(25, 32'h8D0F0000, 2, 2'b11, 1'b0, 32'h10000000, 32'h8000FF78, 32'h8000FF78, 5'd15, "LW seed regression");
        check_step(26, 32'h8D0F0004, 2, 2'b11, 1'b0, 32'h10000004, 32'h7F018000, 32'h7F018000, 5'd15, "LW adjacent regression");
        check_step(27, 32'h25100004, 0, 2'b11, 1'b0, 32'h00000000, 32'h10000004, 32'h00000000, 5'd16, "Base plus 4");
        check_step(28, 32'h8211FFFF, 2, 2'b00, 1'b0, 32'h10000003, 32'hFFFFFF80, 32'h8000FF78, 5'd17, "LB negative address offset");
        check_step(29, 32'h9612FFFE, 2, 2'b01, 1'b1, 32'h10000002, 32'h00008000, 32'h8000FF78, 5'd18, "LHU negative address offset");
        check_step(30, 32'h81130001, 2, 2'b00, 1'b0, 32'h10000001, 32'hFFFFFFFF, 32'h8000FF78, 5'd19, "Load-use setup");
        check_step(31, 32'h22740002, 0, 2'b11, 1'b0, 32'h00000000, 32'h00000001, 32'h00000000, 5'd20, "Immediate use of loaded register");
        check_step(32, 32'h91000003, 2, 2'b00, 1'b1, 32'h10000003, 32'h00000080, 32'h8000FF78, 5'd0, "LBU targeting architectural zero");
        check_step(33, 32'h20150001, 0, 2'b11, 1'b0, 32'h00000000, 32'h00000001, 32'h00000000, 5'd21, "Read zero after LBU");
        check_step(34, 32'h91160000, 2, 2'b00, 1'b1, 32'h10000000, 32'h00000078, 32'h8000FF78, 5'd22, "Load before dependent store");
        check_step(35, 32'hA1160005, 1, 2'b00, 1'b0, 32'h10000005, 32'h00000078, 32'h7F017800, 5'd22, "Dependent SB into adjacent word");
        check_step(36, 32'h8D170004, 2, 2'b11, 1'b0, 32'h10000004, 32'h7F017800, 32'h7F017800, 5'd23, "LW after dependent SB");
        check_step(37, 32'hA5090004, 1, 2'b01, 1'b0, 32'h10000004, 32'h8000FF78, 32'h7F01FF78, 5'd9, "SH low half into adjacent word");
        check_step(38, 32'h85180004, 2, 2'b01, 1'b0, 32'h10000004, 32'hFFFFFF78, 32'h7F01FF78, 5'd24, "LH after SH");
        check_step(39, 32'h95190004, 2, 2'b01, 1'b1, 32'h10000004, 32'h0000FF78, 32'h7F01FF78, 5'd25, "LHU after SH");
        check_step(40, 32'h8D170000, 2, 2'b11, 1'b0, 32'h10000000, 32'h8000FF78, 32'h8000FF78, 5'd23, "Original word preserved");
        check_step(41, 32'h3C1A7FFF, 0, 2'b11, 1'b0, 32'h00000000, 32'h7FFF0000, 32'h00000000, 5'd26, "Stack base upper");
        check_step(42, 32'h375AF000, 0, 2'b11, 1'b0, 32'h00000000, 32'h7FFFF000, 32'h00000000, 5'd26, "Stack base lower");
        check_step(43, 32'hAF4A0000, 1, 2'b11, 1'b0, 32'h7FFFF000, 32'h7F018000, 32'h7F018000, 5'd10, "Stack SW seed");
        check_step(44, 32'h875B0000, 2, 2'b01, 1'b0, 32'h7FFFF000, 32'hFFFF8000, 32'h7F018000, 5'd27, "Stack LH signed");
        check_step(45, 32'h975B0002, 2, 2'b01, 1'b1, 32'h7FFFF002, 32'h00007F01, 32'h7F018000, 5'd27, "Stack LHU positive");
        check_step(46, 32'h935C0001, 2, 2'b00, 1'b1, 32'h7FFFF001, 32'h00000080, 32'h7F018000, 5'd28, "Stack LBU");
        check_step(47, 32'h835C0003, 2, 2'b00, 1'b0, 32'h7FFFF003, 32'h0000007F, 32'h7F018000, 5'd28, "Stack LB");
        check_step(48, 32'hA75B0000, 1, 2'b01, 1'b0, 32'h7FFFF000, 32'h00007F01, 32'h7F017F01, 5'd27, "Stack SH positive");
        check_step(49, 32'h875D0000, 2, 2'b01, 1'b0, 32'h7FFFF000, 32'h00007F01, 32'h7F017F01, 5'd29, "LH positive low half");
        check_step(50, 32'h975D0000, 2, 2'b01, 1'b1, 32'h7FFFF000, 32'h00007F01, 32'h7F017F01, 5'd29, "LHU positive low half");
        check_step(51, 32'h8F5E0000, 2, 2'b11, 1'b0, 32'h7FFFF000, 32'h7F017F01, 32'h7F017F01, 5'd30, "Stack LW regression");
        check_step(52, 32'h9210FFFF, 2, 2'b00, 1'b1, 32'h10000003, 32'h00000080, 32'h8000FF78, 5'd16, "Load destination equals base");
        check_step(53, 32'h261F0001, 0, 2'b11, 1'b0, 32'h00000000, 32'h00000081, 32'h00000000, 5'd31, "Dependent ADDIU after load");
        $display("==========================================");
        $display("Total Tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);
        if (failed != 0 || passed != 54) $fatal(1, "LOAD SIZE TESTS FAILED");
        $display("ALL 54 LOAD SIZE CHECKS PASSED");
        $finish;
    end
endmodule
