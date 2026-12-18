`timescale 1ns/1ps
module store_size_tb;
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

    // Inject test instructions after the ROM's initial readmemh.
    // The instructor ROM swaps byte order on output.
    task put_inst(input integer index, input [31:0] inst);
        dut.instruction_memory.rom[index] =
            {inst[7:0], inst[15:8], inst[23:16], inst[31:24]};
    endtask

    // Inspect actual byte banks without changing memory.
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

    // kind: 0 = setup register instruction, 1 = store, 2 = LW.
    task check_step(
        input integer index, input [31:0] inst,
        input integer kind, input [1:0] size,
        input [31:0] addr, input [31:0] value,
        input [31:0] word_after, input [4:0] dest,
        input string name
    );
        reg ok;
        begin
            // Enter 1 ns after fetch, before the falling-edge memory read.
            ok = (dut.pc_current === (32'h00400000 + 4*index)) &&
                 (dut.pc_next === (32'h00400004 + 4*index)) &&
                 (dut.instruction === inst) &&
                 (dut.mem_size === size) &&
                 (dut.mem_write === (kind == 1)) &&
                 (dut.mem_read === (kind == 2)) &&
                 (dut.reg_write === (kind != 1)) &&
                 (dut.mem_to_reg === (kind == 2)) &&
                 (dut.branch === 1'b0) && (dut.jump === 1'b0) &&
                 (dut.reg_dst === 1'b0) && (dut.alu_src === 1'b1);
            if (kind != 0)
                ok = ok && (dut.alu_result === addr) &&
                     (dut.alu_func === 6'b100000) &&
                     (dut.imm_zero_ext === 1'b0) &&
                     (dut.lui_writeback === 1'b0);
            if (kind == 1)
                ok = ok && (dut.read_data2 === value);
            else
                ok = ok && (dut.write_addr === dest);
            // LW data becomes valid after the falling edge.
            @(negedge clock); #1;
            if (kind != 1)
                ok = ok && (dut.write_data === value);
            if (kind == 2)
                ok = ok && (dut.memory_read_data === value);
            $display("%s PC=%08h INST=%08h size=%b read=%b write=%b address=%08h store=%08h WB=%08h",
                name, dut.pc_current, dut.instruction, dut.mem_size,
                dut.mem_read, dut.mem_write, dut.alu_result, dut.read_data2, dut.write_data);
            @(posedge clock); #1;
            if (kind == 1) begin
                $display("  memory=%08h expected=%08h", stored_word(addr), word_after);
                ok = ok && (stored_word(addr) === word_after);
            end else begin
                $display("  R%0d=%08h expected=%08h", dest, dut.regfile.registers[dest], value);
                ok = ok && (dut.regfile.registers[dest] === value);
            end
            ok = ok && (serial_wren === 1'b0);
            if (ok) begin passed = passed + 1; $display("PASS: %s", name); end
            else begin failed = failed + 1; $display("FAIL: %s", name); end
        end
    endtask

    initial begin
        $dumpfile("store_size_tb.vcd");
        $dumpvars(0, store_size_tb);
        #1;
        for (i=0; i<256; i=i+1) put_inst(i, 32'h00000000);
        put_inst( 0, 32'h3C081000); // Data base
        put_inst( 1, 32'h3C091234); // Seed upper
        put_inst( 2, 32'h35295678); // Seed lower
        put_inst( 3, 32'h3C0AA1B2); // Store source upper
        put_inst( 4, 32'h354AC3D4); // Store source lower
        put_inst( 5, 32'hAD090000); // SW seed word
        put_inst( 6, 32'hAD090004); // SW adjacent guard
        put_inst( 7, 32'h8D0B0000); // LW seed
        put_inst( 8, 32'hA10A0000); // SB offset 0
        put_inst( 9, 32'h8D0B0000); // LW after SB offset 0
        put_inst(10, 32'hA10A0001); // SB offset 1
        put_inst(11, 32'h8D0B0000); // LW after SB offset 1
        put_inst(12, 32'hA10A0002); // SB offset 2
        put_inst(13, 32'h8D0B0000); // LW after SB offset 2
        put_inst(14, 32'hA10A0003); // SB offset 3
        put_inst(15, 32'h8D0B0000); // LW after SB offset 3
        put_inst(16, 32'hAD090000); // SW restore seed
        put_inst(17, 32'hA50A0000); // SH offset 0
        put_inst(18, 32'h8D0B0000); // LW after SH offset 0
        put_inst(19, 32'hA50A0002); // SH offset 2
        put_inst(20, 32'h8D0B0000); // LW after SH offset 2
        put_inst(21, 32'h8D0C0004); // LW adjacent word unchanged
        put_inst(22, 32'h250D0004); // Base plus 4
        put_inst(23, 32'hA1A9FFFF); // SB negative offset
        put_inst(24, 32'h8D0B0000); // LW after negative offset
        put_inst(25, 32'h8D0C0004); // LW guard after negative offset
        put_inst(26, 32'h3C0E7FFF); // Stack base upper
        put_inst(27, 32'h35CEF000); // Stack base lower
        put_inst(28, 32'hADC90000); // Stack SW seed
        put_inst(29, 32'hA1CA0001); // Stack SB offset 1
        put_inst(30, 32'h8DCF0000); // Stack LW after SB
        put_inst(31, 32'hA5CA0002); // Stack SH offset 2
        put_inst(32, 32'h8DCF0000); // Stack LW after SH
        put_inst(33, 32'hAD090000); // SW after subword stores
        put_inst(34, 32'h8D0B0000); // Final LW word regression
        #199; reset = 0;
        @(posedge clock); #1;
        check_step(0, 32'h3C081000, 0, 2'b11, 32'h00000000, 32'h10000000, 32'h00000000, 5'd8, "Data base");
        check_step(1, 32'h3C091234, 0, 2'b11, 32'h00000000, 32'h12340000, 32'h00000000, 5'd9, "Seed upper");
        check_step(2, 32'h35295678, 0, 2'b11, 32'h00000000, 32'h12345678, 32'h00000000, 5'd9, "Seed lower");
        check_step(3, 32'h3C0AA1B2, 0, 2'b11, 32'h00000000, 32'hA1B20000, 32'h00000000, 5'd10, "Store source upper");
        check_step(4, 32'h354AC3D4, 0, 2'b11, 32'h00000000, 32'hA1B2C3D4, 32'h00000000, 5'd10, "Store source lower");
        check_step(5, 32'hAD090000, 1, 2'b11, 32'h10000000, 32'h12345678, 32'h12345678, 5'd9, "SW seed word");
        check_step(6, 32'hAD090004, 1, 2'b11, 32'h10000004, 32'h12345678, 32'h12345678, 5'd9, "SW adjacent guard");
        check_step(7, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'h12345678, 32'h00000000, 5'd11, "LW seed");
        check_step(8, 32'hA10A0000, 1, 2'b00, 32'h10000000, 32'hA1B2C3D4, 32'h123456D4, 5'd10, "SB offset 0");
        check_step(9, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'h123456D4, 32'h00000000, 5'd11, "LW after SB offset 0");
        check_step(10, 32'hA10A0001, 1, 2'b00, 32'h10000001, 32'hA1B2C3D4, 32'h1234D4D4, 5'd10, "SB offset 1");
        check_step(11, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'h1234D4D4, 32'h00000000, 5'd11, "LW after SB offset 1");
        check_step(12, 32'hA10A0002, 1, 2'b00, 32'h10000002, 32'hA1B2C3D4, 32'h12D4D4D4, 5'd10, "SB offset 2");
        check_step(13, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'h12D4D4D4, 32'h00000000, 5'd11, "LW after SB offset 2");
        check_step(14, 32'hA10A0003, 1, 2'b00, 32'h10000003, 32'hA1B2C3D4, 32'hD4D4D4D4, 5'd10, "SB offset 3");
        check_step(15, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'hD4D4D4D4, 32'h00000000, 5'd11, "LW after SB offset 3");
        check_step(16, 32'hAD090000, 1, 2'b11, 32'h10000000, 32'h12345678, 32'h12345678, 5'd9, "SW restore seed");
        check_step(17, 32'hA50A0000, 1, 2'b01, 32'h10000000, 32'hA1B2C3D4, 32'h1234C3D4, 5'd10, "SH offset 0");
        check_step(18, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'h1234C3D4, 32'h00000000, 5'd11, "LW after SH offset 0");
        check_step(19, 32'hA50A0002, 1, 2'b01, 32'h10000002, 32'hA1B2C3D4, 32'hC3D4C3D4, 5'd10, "SH offset 2");
        check_step(20, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'hC3D4C3D4, 32'h00000000, 5'd11, "LW after SH offset 2");
        check_step(21, 32'h8D0C0004, 2, 2'b11, 32'h10000004, 32'h12345678, 32'h00000000, 5'd12, "LW adjacent word unchanged");
        check_step(22, 32'h250D0004, 0, 2'b11, 32'h00000000, 32'h10000004, 32'h00000000, 5'd13, "Base plus 4");
        check_step(23, 32'hA1A9FFFF, 1, 2'b00, 32'h10000003, 32'h12345678, 32'h78D4C3D4, 5'd9, "SB negative offset");
        check_step(24, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'h78D4C3D4, 32'h00000000, 5'd11, "LW after negative offset");
        check_step(25, 32'h8D0C0004, 2, 2'b11, 32'h10000004, 32'h12345678, 32'h00000000, 5'd12, "LW guard after negative offset");
        check_step(26, 32'h3C0E7FFF, 0, 2'b11, 32'h00000000, 32'h7FFF0000, 32'h00000000, 5'd14, "Stack base upper");
        check_step(27, 32'h35CEF000, 0, 2'b11, 32'h00000000, 32'h7FFFF000, 32'h00000000, 5'd14, "Stack base lower");
        check_step(28, 32'hADC90000, 1, 2'b11, 32'h7FFFF000, 32'h12345678, 32'h12345678, 5'd9, "Stack SW seed");
        check_step(29, 32'hA1CA0001, 1, 2'b00, 32'h7FFFF001, 32'hA1B2C3D4, 32'h1234D478, 5'd10, "Stack SB offset 1");
        check_step(30, 32'h8DCF0000, 2, 2'b11, 32'h7FFFF000, 32'h1234D478, 32'h00000000, 5'd15, "Stack LW after SB");
        check_step(31, 32'hA5CA0002, 1, 2'b01, 32'h7FFFF002, 32'hA1B2C3D4, 32'hC3D4D478, 5'd10, "Stack SH offset 2");
        check_step(32, 32'h8DCF0000, 2, 2'b11, 32'h7FFFF000, 32'hC3D4D478, 32'h00000000, 5'd15, "Stack LW after SH");
        check_step(33, 32'hAD090000, 1, 2'b11, 32'h10000000, 32'h12345678, 32'h12345678, 5'd9, "SW after subword stores");
        check_step(34, 32'h8D0B0000, 2, 2'b11, 32'h10000000, 32'h12345678, 32'h00000000, 5'd11, "Final LW word regression");
        $display("==========================================");
        $display("Total Tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);
        if (failed != 0 || passed != 35) $fatal(1, "STORE SIZE TESTS FAILED");
        $display("ALL 35 STORE SIZE CHECKS PASSED");
        $finish;
    end
endmodule
