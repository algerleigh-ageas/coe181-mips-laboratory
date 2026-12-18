`timescale 1ns/1ps

module testbench;

    reg clock = 1'b0;
    reg reset = 1'b1;

    wire [7:0] serial_out;
    wire serial_rden;
    wire serial_wren;

    integer i;
    integer passed = 0;
    integer failed = 0;

    // 50 MHz clock
    always #10 clock = ~clock;

    // release reset before first instruction fetch
    initial begin
        #200 reset = 1'b0;
    end

    processor dut (
        .clock(clock),
        .reset(reset),
        .serial_in(8'b0),
        .serial_valid_in(1'b0),
        .serial_ready_in(1'b1),
        .serial_rden_out(serial_rden),
        .serial_out(serial_out),
        .serial_wren_out(serial_wren)
    );

    // expose each architectural register as a waveform signal
    genvar g;
    generate
        for (g = 0; g < 32; g = g + 1) begin : register_view
            wire [31:0] value;
            if (g == 0)
                assign value = 32'b0;
            else
                assign value = dut.regfile.registers[g];
        end
    endgenerate

    // capture all processor signals and register views
    initial begin
        $dumpfile("lab7-test.vcd");
        $dumpvars(0, testbench);
    end

    // compare actual and expected values, including unknown bits
    task check;
        input [255:0] name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual === expected) begin
                $display("PASS: %0s | actual=%08h expected=%08h",
                         name, actual, expected);
                passed = passed + 1;
            end else begin
                $display("FAIL: %0s | actual=%08h expected=%08h",
                         name, actual, expected);
                failed = failed + 1;
            end
        end
    endtask

    // check the first fetch and first register write after NBA updates
    initial begin
        @(negedge reset);
        @(posedge clock);
        #1;
        check("First PC", dut.pc_current, 32'h00400000);
        check("First instruction", dut.instruction, 32'h200A4000);
        @(posedge clock);
        #1;
        check("First R[10] write", dut.regfile.registers[10], 32'h00004000);
    end

    // show the executing instruction before each rising-edge write
    // only trace the 224 defined instructions; later ROM words are uninitialized
    always @(posedge clock) begin
        if (!reset && dut.pc_current >= 32'h00400000 &&
                      dut.pc_current <= 32'h0040037C) begin
            $display("[%0t ns] PC=%08h INST=%08h", $time, dut.pc_current, dut.instruction);
            $display("  reg_dst=%b reg_write=%b alu_src=%b alu_func=%06b mem_read=%b mem_write=%b mem_to_reg=%b",
                     dut.reg_dst, dut.reg_write, dut.alu_src, dut.alu_func,
                     dut.mem_read, dut.mem_write, dut.mem_to_reg);
            $display("  rs=%0d rt=%0d rd=%0d A=%08h B=%08h ALU=%08h",
                     dut.rs, dut.rt, dut.rd, dut.read_data1,
                     dut.alu_operand_b, dut.alu_result);
            $display("  memory_read=%08h store_data=%08h write_addr=%0d write_data=%08h",
                     dut.memory_read_data, dut.read_data2, dut.write_addr,
                     dut.write_data);
        end

        if (!reset && serial_wren)
            $display("[%0t ns] Serial: %c", $time, serial_out);
    end

    // final register snapshot at 5 us
    initial begin
        $timeformat(-9, 0, "", 0);
        #5000;

        $display("==========================================");
        $display("FINAL REGISTER VALUES AT 5000 ns");
        $display("==========================================");
        $display("R[0] = 00000000 (architectural zero)");
        for (i = 1; i < 32; i = i + 1)
            $display("R[%0d] = %08h", i, dut.regfile.registers[i]);

        // independently derived from the supplied disassembly
        $display("==========================================");
        $display("FINAL BENCHMARK CHECKS");
        check("R[10] t2", dut.regfile.registers[10], 32'h00000000);
        check("R[11] t3", dut.regfile.registers[11], 32'h1AB00003);
        check("R[12] t4", dut.regfile.registers[12], 32'h0DEC0DED);
        check("R[13] t5", dut.regfile.registers[13], 32'hC0DE0ACE);
        check("R[14] t6", dut.regfile.registers[14], 32'h00000000);
        check("R[20] s4", dut.regfile.registers[20], 32'h20000000);

        $display("==========================================");
        $display("Total Tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);
        $display("==========================================");

        if (failed != 0)
            $fatal(1, "BENCHMARK TESTS FAILED");
        else
            $display("ALL 9 BENCHMARK CHECKS PASSED");

        $finish;
    end

endmodule
