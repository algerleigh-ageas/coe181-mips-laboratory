`timescale 1ns/1ps

module register_file_tb;
    reg clock, write_en;
    reg [4:0] read_addr1, read_addr2, write_addr;
    reg [31:0] write_data;
    wire [31:0] read_data1, read_data2;
    reg [31:0] zero_before;

    register_file dut (
        .clock(clock), .write_en(write_en),
        .read_addr1(read_addr1), .read_addr2(read_addr2),
        .write_addr(write_addr), .write_data(write_data),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    // 10 ns clock period; rising edges at 5, 15, 25, ... ns.
    always #5 clock = ~clock;

    // Compare both read outputs, including detection of X/Z values.
    task expect_reads;
        input [31:0] expected1, expected2;
        input [8*80-1:0] description;
        begin
            if ((read_data1 !== expected1) || (read_data2 !== expected2))
                $fatal(1, "[%0t] FAIL: %0s; expected %h / %h, got %h / %h",
                       $time, description, expected1, expected2,
                       read_data1, read_data2);
            $display("[%0t] PASS: %0s", $time, description);
        end
    endtask

    initial begin
        $timeformat(-9, 0, " ns", 8);
        $dumpfile("register_file_tb.vcd");
        $dumpvars(0, register_file_tb);
        clock = 0;
        write_en = 0;
        read_addr1 = 0;
        read_addr2 = 0;
        write_addr = 0;
        write_data = 0;

        // Test 1: R0 must read zero even before any write.
        #1;
        expect_reads(32'd0, 32'd0, "R0 on both read ports at startup");

        // Test 2: Write R5 = 25 on a rising edge.
        @(negedge clock);
        write_en = 1;
        write_addr = 5'd5;
        write_data = 32'd25;
        read_addr1 = 5'd5;
        @(posedge clock);
        #1; // Allow nonblocking assignment and read outputs to settle.
        expect_reads(32'd25, 32'd0, "Write R5 = 25");

        // Test 3: Write R9 = 60 and read R5 and R9 simultaneously.
        @(negedge clock);
        write_addr = 5'd9;
        write_data = 32'd60;
        read_addr2 = 5'd9;
        @(posedge clock);
        #1;
        expect_reads(32'd25, 32'd60, "Independent simultaneous reads");

        // Test 4: Swap read addresses without waiting for a clock edge.
        #1;
        read_addr1 = 5'd9;
        read_addr2 = 5'd5;
        #1;
        expect_reads(32'd60, 32'd25, "Asynchronous read address change");

        // Test 5: Prepare a new R5 value while clock is still high.
        // The value must remain 25 until the next rising edge.
        write_addr = 5'd5;
        write_data = 32'd99;
        read_addr1 = 5'd5;
        read_addr2 = 5'd9;
        #1;
        expect_reads(32'd25, 32'd60, "No write before clock edge");
        @(negedge clock);
        #1;
        expect_reads(32'd25, 32'd60, "No write on falling edge");
        @(posedge clock);
        #1;
        expect_reads(32'd99, 32'd60, "Write on rising edge only");

        // Test 6: Disabled writes must preserve the old value.
        @(negedge clock);
        write_en = 0;
        write_addr = 5'd5;
        write_data = 32'd123;
        @(posedge clock);
        #1;
        expect_reads(32'd99, 32'd60, "Write enable low preserves R5");

        // Test 7: Attempt to overwrite R0 with a nonzero value.
        // Inspect the internal slot as well, since its read output is
        // hardwired to zero and could otherwise mask an accidental write.
        @(negedge clock);
        zero_before = dut.registers[0];
        write_en = 1;
        write_addr = 5'd0;
        write_data = 32'hDEADBEEF;
        read_addr1 = 5'd0;
        read_addr2 = 5'd0;
        @(posedge clock);
        #1;
        expect_reads(32'd0, 32'd0, "R0 remains zero after write attempt");
        if (dut.registers[0] !== zero_before)
            $fatal(1, "FAIL: internal R0 storage was modified");
        $display("[%0t] PASS: write to R0 ignored", $time);

        // Test 8: Highest register address and full 32-bit data width.
        @(negedge clock);
        write_addr = 5'd31;
        write_data = 32'h89ABCDEF;
        read_addr1 = 5'd31;
        read_addr2 = 5'd5;
        @(posedge clock);
        #1;
        expect_reads(32'h89ABCDEF, 32'd99, "R31 and full-width data");

        @(negedge clock);
        write_en = 0;
        read_addr1 = 5'd9;
        read_addr2 = 5'd31;
        #1;
        expect_reads(32'd60, 32'h89ABCDEF, "Other registers preserved");
        $display("ALL REGISTER FILE TESTS PASSED");
        #4;
        $finish;
    end
endmodule
