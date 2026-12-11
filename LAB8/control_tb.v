`timescale 1ns/1ps

module control_tb;

    reg [31:0] instruction;

    wire alu_src;
    wire [5:0] alu_func;
    wire reg_dst;
    wire mem_to_reg;
    wire reg_write;
    wire mem_read;
    wire mem_write;

    integer passed = 0;
    integer failed = 0;

    // control unit
    control dut (
        .instruction(instruction),
        .alu_src(alu_src),
        .alu_func(alu_func),
        .reg_dst(reg_dst),
        .mem_to_reg(mem_to_reg),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write)
    );

    // verify outputs
    task check;
        input [31:0] inst;
        input [11:0] expected;
        input [127:0] name;

        reg [11:0] actual;

        begin
            instruction = inst;
            #10;

            actual = {
                reg_dst,
                reg_write,
                alu_src,
                alu_func,
                mem_read,
                mem_write,
                mem_to_reg
            };

            $display("------------------------------------------");
            $display("Instruction: %0s", name);
            $display("Machine Code: %h", instruction);
            $display("Opcode: %b", instruction[31:26]);
            $display("Function: %b", instruction[5:0]);
            $display("");
            $display("Signal       Actual    Expected");
            $display("reg_dst      %b         %b", reg_dst, expected[11]);
            $display("reg_write    %b         %b", reg_write, expected[10]);
            $display("alu_src      %b         %b", alu_src, expected[9]);
            $display("alu_func     %b    %b", alu_func, expected[8:3]);
            $display("mem_read     %b         %b", mem_read, expected[2]);
            $display("mem_write    %b         %b", mem_write, expected[1]);
            $display("mem_to_reg   %b         %b", mem_to_reg, expected[0]);

            if (actual === expected) begin
                $display("Result: PASS");
                passed = passed + 1;
            end
            else begin
                $display("Result: FAIL");
                failed = failed + 1;
            end

            $display("");
        end
    endtask

    initial begin

        // waveform
        $dumpfile("control_tb.vcd");
        $dumpvars(0, control_tb);

        // supported instructions
        check(32'h012A4020, {3'b110, 6'b100000, 3'b000}, "ADD");
        check(32'h200A4000, {3'b011, 6'b100000, 3'b000}, "ADDI");
        check(32'h012A4022, {3'b110, 6'b100010, 3'b000}, "SUB");
        check(32'h012A4024, {3'b110, 6'b100100, 3'b000}, "AND");
        check(32'h012A4025, {3'b110, 6'b100101, 3'b000}, "OR");
        check(32'h012A4027, {3'b110, 6'b100111, 3'b000}, "NOR");
        check(32'h012A4026, {3'b110, 6'b100110, 3'b000}, "XOR");
        check(32'h8D280004, {3'b011, 6'b100000, 3'b101}, "LW");
        check(32'hAD280004, {3'b001, 6'b100000, 3'b010}, "SW");

        // unsupported instructions
        check(32'h00000000, {3'b000, 6'b100000, 3'b000}, "NOP");
        check(32'h112A0001, {3'b000, 6'b100000, 3'b000}, "BEQ");
        check(32'h012A4021, {3'b000, 6'b100000, 3'b000}, "ADDU");

        // repeated transitions
        check(32'h8D280004, {3'b011, 6'b100000, 3'b101}, "LW repeat");
        check(32'hAD280004, {3'b001, 6'b100000, 3'b010}, "SW repeat");
        check(32'h012A4020, {3'b110, 6'b100000, 3'b000}, "ADD repeat");

        // final results
        $display("==========================================");
        $display("Total Tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);
        $display("==========================================");

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1, "TESTS FAILED");

        $finish;

    end

endmodule