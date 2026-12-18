`timescale 1ns/1ps

module upper_compare_tb;
    reg clock = 1'b0;
    reg reset = 1'b1;
    wire [7:0] serial_out;
    wire serial_rden, serial_wren;
    integer i;
    integer passed = 0;
    integer failed = 0;

    always #10 clock = ~clock;

    processor dut (
        .clock(clock), .reset(reset), .serial_in(8'b0),
        .serial_valid_in(1'b0), .serial_ready_in(1'b1),
        .serial_out(serial_out), .serial_rden_out(serial_rden),
        .serial_wren_out(serial_wren)
    );

    // The instructor ROM reverses bytes at its output. Inject the test
    // program after its initial $readmemh, before the first clock edge.
    // This is testbench-only; no production ROM module is modified.
    task put_inst(input integer index, input [31:0] inst);
        begin
            dut.instruction_memory.rom[index] =
                {inst[7:0], inst[15:8], inst[23:16], inst[31:24]};
        end
    endtask

    task check_step(
        input integer index,
        input [31:0] inst,
        input expected_lui,
        input expected_zero,
        input expected_src,
        input [5:0] expected_func,
        input [4:0] expected_rd,
        input [31:0] expected_a,
        input [31:0] expected_b,
        input [31:0] expected_alu,
        input [31:0] expected_result,
        input string name
    );
        reg ok;
        begin
            // Called 1 ns after the fetch edge; decode/ALU have settled.
            ok = (dut.pc_current === (32'h00400000 + 4*index)) &&
                 (dut.pc_next === (32'h00400004 + 4*index)) &&
                 (dut.instruction === inst) &&
                 (dut.lui_writeback === expected_lui) &&
                 (dut.imm_zero_ext === expected_zero) &&
                 (dut.alu_src === expected_src) &&
                 (dut.alu_func === expected_func) &&
                 (dut.reg_dst === !expected_src) &&
                 (dut.read_data1 === expected_a) &&
                 (dut.alu_operand_b === expected_b) &&
                 (dut.alu_result === expected_alu) &&
                 (dut.normal_write_data === expected_alu) &&
                 (dut.lui_data === {inst[15:0], 16'h0000}) &&
                 (dut.write_data === expected_result) &&
                 (dut.write_addr === expected_rd) &&
                 (dut.reg_write === 1'b1) &&
                 (dut.mem_to_reg === 1'b0) &&
                 (dut.mem_read === 1'b0) &&
                 (dut.mem_write === 1'b0) &&
                 (dut.branch === 1'b0) && (dut.jump === 1'b0);

            $display("%s PC=%08h INST=%08h LUI=%b zero=%b src=%b func=%06b A=%08h B=%08h ALU=%08h WB=%08h expected=%08h dest=%0d",
                     name, dut.pc_current, dut.instruction,
                     dut.lui_writeback, dut.imm_zero_ext, dut.alu_src, dut.alu_func,
                     dut.read_data1, dut.alu_operand_b,
                     dut.alu_result, dut.write_data, expected_result, dut.write_addr);

            // Register write commits at the next positive edge.
            // Wait beyond nonblocking assignments before inspecting it.
            @(posedge clock); #1;
            if (expected_rd != 0)
                ok = ok && (dut.regfile.registers[expected_rd] === expected_result);
            // For $zero, the next instruction explicitly reads it.
            if (ok) begin
                passed = passed + 1;
                $display("PASS: %s", name);
            end else begin
                failed = failed + 1;
                $display("FAIL: %s", name);
            end
        end
    endtask

    initial begin
        $dumpfile("upper_compare_tb.vcd");
        $dumpvars(0, upper_compare_tb);
        #1;
        for (i = 0; i < 256; i = i + 1)
            put_inst(i, 32'h00000000);

        put_inst( 0, 32'h3C081234); // LUI normal immediate
        put_inst( 1, 32'h3C098000); // LUI sign-bit boundary
        put_inst( 2, 32'h3C0AFFFF); // LUI all ones
        put_inst( 3, 32'h3C0B0000); // LUI zero
        put_inst( 4, 32'h350C5678); // ORI after LUI
        put_inst( 5, 32'h240DFFFF); // ADDIU negative setup
        put_inst( 6, 32'h200E0001); // ADDI positive setup
        put_inst( 7, 32'h01AE782A); // SLT negative vs positive
        put_inst( 8, 32'h01AE802B); // SLTU negative bits vs positive
        put_inst( 9, 32'h01CD882A); // SLT positive vs negative
        put_inst(10, 32'h01CD902B); // SLTU positive vs negative bits
        put_inst(11, 32'h012A982A); // SLT two negative values
        put_inst(12, 32'h012AA02B); // SLTU two high unsigned values
        put_inst(13, 32'h01ADA82A); // SLT equal
        put_inst(14, 32'h01ADB02B); // SLTU equal
        put_inst(15, 32'h0009B82A); // SLT zero vs minimum signed
        put_inst(16, 32'h0009C02B); // SLTU zero vs high unsigned
        put_inst(17, 32'h3C00FFFF); // LUI targets architectural zero
        put_inst(18, 32'h20190001); // ADDI reads zero after LUI
        put_inst(19, 32'h018EC82A); // SLT positive greater than positive
        put_inst(20, 32'h01CCC82B); // SLTU smaller positive
        put_inst(21, 32'h31AAFFFF); // ANDI regression
        put_inst(22, 32'h39ADFFFF); // XORI regression
        put_inst(23, 32'h01C97021); // ADDU regression
        put_inst(24, 32'h01C97023); // SUBU regression

        #199 reset = 1'b0;
        @(posedge clock); #1;
        check_step( 0, 32'h3C081234, 1'b1, 1'b0, 1'b1, 6'b100000, 5'd8, 32'h00000000, 32'h00001234, 32'h00001234, 32'h12340000, "LUI normal immediate");
        check_step( 1, 32'h3C098000, 1'b1, 1'b0, 1'b1, 6'b100000, 5'd9, 32'h00000000, 32'hFFFF8000, 32'hFFFF8000, 32'h80000000, "LUI sign-bit boundary");
        check_step( 2, 32'h3C0AFFFF, 1'b1, 1'b0, 1'b1, 6'b100000, 5'd10, 32'h00000000, 32'hFFFFFFFF, 32'hFFFFFFFF, 32'hFFFF0000, "LUI all ones");
        check_step( 3, 32'h3C0B0000, 1'b1, 1'b0, 1'b1, 6'b100000, 5'd11, 32'h00000000, 32'h00000000, 32'h00000000, 32'h00000000, "LUI zero");
        check_step( 4, 32'h350C5678, 1'b0, 1'b1, 1'b1, 6'b100101, 5'd12, 32'h12340000, 32'h00005678, 32'h12345678, 32'h12345678, "ORI after LUI");
        check_step( 5, 32'h240DFFFF, 1'b0, 1'b0, 1'b1, 6'b100001, 5'd13, 32'h00000000, 32'hFFFFFFFF, 32'hFFFFFFFF, 32'hFFFFFFFF, "ADDIU negative setup");
        check_step( 6, 32'h200E0001, 1'b0, 1'b0, 1'b1, 6'b100000, 5'd14, 32'h00000000, 32'h00000001, 32'h00000001, 32'h00000001, "ADDI positive setup");
        check_step( 7, 32'h01AE782A, 1'b0, 1'b0, 1'b0, 6'b101010, 5'd15, 32'hFFFFFFFF, 32'h00000001, 32'h00000001, 32'h00000001, "SLT negative vs positive");
        check_step( 8, 32'h01AE802B, 1'b0, 1'b0, 1'b0, 6'b101011, 5'd16, 32'hFFFFFFFF, 32'h00000001, 32'h00000000, 32'h00000000, "SLTU negative bits vs positive");
        check_step( 9, 32'h01CD882A, 1'b0, 1'b0, 1'b0, 6'b101010, 5'd17, 32'h00000001, 32'hFFFFFFFF, 32'h00000000, 32'h00000000, "SLT positive vs negative");
        check_step(10, 32'h01CD902B, 1'b0, 1'b0, 1'b0, 6'b101011, 5'd18, 32'h00000001, 32'hFFFFFFFF, 32'h00000001, 32'h00000001, "SLTU positive vs negative bits");
        check_step(11, 32'h012A982A, 1'b0, 1'b0, 1'b0, 6'b101010, 5'd19, 32'h80000000, 32'hFFFF0000, 32'h00000001, 32'h00000001, "SLT two negative values");
        check_step(12, 32'h012AA02B, 1'b0, 1'b0, 1'b0, 6'b101011, 5'd20, 32'h80000000, 32'hFFFF0000, 32'h00000001, 32'h00000001, "SLTU two high unsigned values");
        check_step(13, 32'h01ADA82A, 1'b0, 1'b0, 1'b0, 6'b101010, 5'd21, 32'hFFFFFFFF, 32'hFFFFFFFF, 32'h00000000, 32'h00000000, "SLT equal");
        check_step(14, 32'h01ADB02B, 1'b0, 1'b0, 1'b0, 6'b101011, 5'd22, 32'hFFFFFFFF, 32'hFFFFFFFF, 32'h00000000, 32'h00000000, "SLTU equal");
        check_step(15, 32'h0009B82A, 1'b0, 1'b0, 1'b0, 6'b101010, 5'd23, 32'h00000000, 32'h80000000, 32'h00000000, 32'h00000000, "SLT zero vs minimum signed");
        check_step(16, 32'h0009C02B, 1'b0, 1'b0, 1'b0, 6'b101011, 5'd24, 32'h00000000, 32'h80000000, 32'h00000001, 32'h00000001, "SLTU zero vs high unsigned");
        check_step(17, 32'h3C00FFFF, 1'b1, 1'b0, 1'b1, 6'b100000, 5'd0, 32'h00000000, 32'hFFFFFFFF, 32'hFFFFFFFF, 32'hFFFF0000, "LUI targets architectural zero");
        check_step(18, 32'h20190001, 1'b0, 1'b0, 1'b1, 6'b100000, 5'd25, 32'h00000000, 32'h00000001, 32'h00000001, 32'h00000001, "ADDI reads zero after LUI");
        check_step(19, 32'h018EC82A, 1'b0, 1'b0, 1'b0, 6'b101010, 5'd25, 32'h12345678, 32'h00000001, 32'h00000000, 32'h00000000, "SLT positive greater than positive");
        check_step(20, 32'h01CCC82B, 1'b0, 1'b0, 1'b0, 6'b101011, 5'd25, 32'h00000001, 32'h12345678, 32'h00000001, 32'h00000001, "SLTU smaller positive");
        check_step(21, 32'h31AAFFFF, 1'b0, 1'b1, 1'b1, 6'b100100, 5'd10, 32'hFFFFFFFF, 32'h0000FFFF, 32'h0000FFFF, 32'h0000FFFF, "ANDI regression");
        check_step(22, 32'h39ADFFFF, 1'b0, 1'b1, 1'b1, 6'b100110, 5'd13, 32'hFFFFFFFF, 32'h0000FFFF, 32'hFFFF0000, 32'hFFFF0000, "XORI regression");
        check_step(23, 32'h01C97021, 1'b0, 1'b0, 1'b0, 6'b100001, 5'd14, 32'h00000001, 32'h80000000, 32'h80000001, 32'h80000001, "ADDU regression");
        check_step(24, 32'h01C97023, 1'b0, 1'b0, 1'b0, 6'b100011, 5'd14, 32'h80000001, 32'h80000000, 32'h00000001, 32'h00000001, "SUBU regression");

        $display("==========================================");
        $display("Total Tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);
        if (failed != 0) $fatal(1, "UPPER IMMEDIATE AND COMPARISON TESTS FAILED");
        $display("ALL 25 UPPER IMMEDIATE AND COMPARISON CHECKS PASSED");
        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "Simulation timeout");
    end
endmodule
