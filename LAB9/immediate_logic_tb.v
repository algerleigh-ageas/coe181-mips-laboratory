`timescale 1ns/1ps

module immediate_logic_tb;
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
        input expected_zero,
        input expected_src,
        input [5:0] expected_func,
        input [4:0] expected_rd,
        input [31:0] expected_a,
        input [31:0] expected_b,
        input [31:0] expected_result,
        input string name
    );
        reg ok;
        begin
            // Called 1 ns after the fetch edge; decode/ALU have settled.
            ok = (dut.pc_current === (32'h00400000 + 4*index)) &&
                 (dut.pc_next === (32'h00400004 + 4*index)) &&
                 (dut.instruction === inst) &&
                 (dut.imm_zero_ext === expected_zero) &&
                 (dut.alu_src === expected_src) &&
                 (dut.alu_func === expected_func) &&
                 (dut.reg_dst === !expected_src) &&
                 (dut.read_data1 === expected_a) &&
                 (dut.alu_operand_b === expected_b) &&
                 (dut.alu_result === expected_result) &&
                 (dut.write_data === expected_result) &&
                 (dut.write_addr === expected_rd) &&
                 (dut.reg_write === 1'b1) &&
                 (dut.mem_to_reg === 1'b0) &&
                 (dut.mem_read === 1'b0) &&
                 (dut.mem_write === 1'b0) &&
                 (dut.branch === 1'b0) && (dut.jump === 1'b0);

            $display("%s PC=%08h INST=%08h zero=%b src=%b ALU=%06b A=%08h B=%08h result=%08h expected=%08h dest=%0d",
                     name, dut.pc_current, dut.instruction,
                     dut.imm_zero_ext, dut.alu_src, dut.alu_func,
                     dut.read_data1, dut.alu_operand_b,
                     dut.alu_result, expected_result, dut.write_addr);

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
        $dumpfile("immediate_logic_tb.vcd");
        $dumpvars(0, immediate_logic_tb);
        #1;
        for (i = 0; i < 256; i = i + 1)
            put_inst(i, 32'h00000000);

        put_inst( 0, 32'h2008FFFF); // addi  t0,zero,-1
        put_inst( 1, 32'h31098001); // andi  t1,t0,0x8001
        put_inst( 2, 32'h340AFFFF); // ori   t2,zero,0xffff
        put_inst( 3, 32'h390BFFFF); // xori  t3,t0,0xffff
        put_inst( 4, 32'h310C0000); // andi  t4,t0,0
        put_inst( 5, 32'h352D7FFE); // ori   t5,t1,0x7ffe
        put_inst( 6, 32'h394EFFFF); // xori  t6,t2,0xffff
        put_inst( 7, 32'h240F8000); // addiu t7,zero,-32768
        put_inst( 8, 32'h2150FFFF); // addi  s0,t2,-1
        put_inst( 9, 32'h012A8821); // addu  s1,t1,t2
        put_inst(10, 32'h012A9023); // subu  s2,t1,t2
        put_inst(11, 32'h010F9824); // and   s3,t0,t7
        put_inst(12, 32'h3500FFFF); // ori   zero,t0,0xffff
        put_inst(13, 32'h20140001); // addi  s4,zero,1

        #199 reset = 1'b0;
        @(posedge clock); #1;
        check_step( 0,32'h2008FFFF,0,1,6'b100000, 8,32'h00000000,32'hFFFFFFFF,32'hFFFFFFFF,"ADDI setup / sign extension");
        check_step( 1,32'h31098001,1,1,6'b100100, 9,32'hFFFFFFFF,32'h00008001,32'h00008001,"ANDI high bit set");
        check_step( 2,32'h340AFFFF,1,1,6'b100101,10,32'h00000000,32'h0000FFFF,32'h0000FFFF,"ORI all immediate bits set");
        check_step( 3,32'h390BFFFF,1,1,6'b100110,11,32'hFFFFFFFF,32'h0000FFFF,32'hFFFF0000,"XORI high bits preserved");
        check_step( 4,32'h310C0000,1,1,6'b100100,12,32'hFFFFFFFF,32'h00000000,32'h00000000,"ANDI zero immediate");
        check_step( 5,32'h352D7FFE,1,1,6'b100101,13,32'h00008001,32'h00007FFE,32'h0000FFFF,"ORI combines bits");
        check_step( 6,32'h394EFFFF,1,1,6'b100110,14,32'h0000FFFF,32'h0000FFFF,32'h00000000,"XORI equal operands");
        check_step( 7,32'h240F8000,0,1,6'b100001,15,32'h00000000,32'hFFFF8000,32'hFFFF8000,"ADDIU sign extension regression");
        check_step( 8,32'h2150FFFF,0,1,6'b100000,16,32'h0000FFFF,32'hFFFFFFFF,32'h0000FFFE,"ADDI sign extension regression");
        check_step( 9,32'h012A8821,0,0,6'b100001,17,32'h00008001,32'h0000FFFF,32'h00018000,"ADDU integrated regression");
        check_step(10,32'h012A9023,0,0,6'b100011,18,32'h00008001,32'h0000FFFF,32'hFFFF8002,"SUBU integrated regression");
        check_step(11,32'h010F9824,0,0,6'b100100,19,32'hFFFFFFFF,32'hFFFF8000,32'hFFFF8000,"AND register operand regression");
        check_step(12,32'h3500FFFF,1,1,6'b100101, 0,32'hFFFFFFFF,32'h0000FFFF,32'hFFFFFFFF,"ORI targets architectural zero");
        check_step(13,32'h20140001,0,1,6'b100000,20,32'h00000000,32'h00000001,32'h00000001,"Read architectural zero after ORI");

        $display("==========================================");
        $display("Total Tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);
        if (failed != 0) $fatal(1, "IMMEDIATE LOGIC TESTS FAILED");
        $display("ALL 14 IMMEDIATE LOGIC CHECKS PASSED");
        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "Simulation timeout");
    end
endmodule
