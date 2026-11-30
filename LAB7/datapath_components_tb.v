`timescale 1ns/1ps

module datapath_components_tb;
    reg clock = 0;
    reg reset;
    reg [31:0] pc_next;
    wire [31:0] pc_current, custom_pc;
    reg [31:0] a, b;
    wire [31:0] sum, mux32_y;
    reg [4:0] mux5_a, mux5_b;
    wire [4:0] mux5_y;
    reg select;
    reg [15:0] immediate;
    wire [31:0] extended;
    integer checks = 0;

    pc pc_dut (.clock(clock), .reset(reset),
               .pc_next(pc_next), .pc_current(pc_current));
    pc #(.RESET_VALUE(32'h003FFFFC)) custom_pc_dut
        (.clock(clock), .reset(reset),
         .pc_next(pc_next), .pc_current(custom_pc));
    adder adder_dut (.a(a), .b(b), .sum(sum));
    mux2 #(.WIDTH(32)) mux32_dut
        (.a(a), .b(b), .select(select), .y(mux32_y));
    mux2 #(.WIDTH(5)) mux5_dut
        (.a(mux5_a), .b(mux5_b), .select(select), .y(mux5_y));
    sign_extender ext_dut (.immediate(immediate), .extended(extended));

    always #5 clock = ~clock;

    // Case inequality detects unexpected X/Z as well as wrong data.
    task check32;
        input [31:0] actual, expected;
        input [8*80-1:0] description;
        begin
            if (actual !== expected)
                $fatal(1, "[%0t] FAIL: %0s; expected %h, got %h",
                       $time, description, expected, actual);
            checks = checks + 1;
            $display("[%0t] PASS: %0s", $time, description);
        end
    endtask

    initial begin
        $timeformat(-9, 0, " ns", 8);
        $dumpfile("datapath_components_tb.vcd");
        $dumpvars(0, datapath_components_tb);
        reset = 1;
        pc_next = 32'h12345678;
        a = 0;
        b = 0;
        mux5_a = 5'd8;
        mux5_b = 5'd31;
        select = 0;
        immediate = 0;

        // PC: reset has priority at the rising edge.
        @(posedge clock); #1;
        check32(pc_current, 32'h00400000, "PC default reset address");
        check32(custom_pc, 32'h003FFFFC, "PC configurable reset address");

        // Normal update, with retention before and at the falling edge.
        reset = 0;
        pc_next = 32'h00400004;
        #1;
        check32(pc_current, 32'h00400000, "PC retains value between edges");
        @(negedge clock); #1;
        check32(pc_current, 32'h00400000, "PC unchanged on falling edge");
        @(posedge clock); #1;
        check32(pc_current, 32'h00400004, "PC accepts next address on rising edge");
        check32(custom_pc, 32'h00400004, "Parameterized PC accepts next address");

        // Arbitrary target demonstrates why PC is separate from the adder.
        @(negedge clock);
        pc_next = 32'h00400020;
        @(posedge clock); #1;
        check32(pc_current, 32'h00400020, "PC accepts nonsequential target");

        // Reset itself is synchronous; it must not immediately change PC.
        reset = 1;
        #1;
        check32(pc_current, 32'h00400020, "Reset assertion is synchronous");
        @(posedge clock); #1;
        check32(pc_current, 32'h00400000, "PC resets on next rising edge");
        check32(custom_pc, 32'h003FFFFC, "Custom reset still takes priority");

        // Combinational checks occur independently of rising clock edges.
        @(negedge clock);
        a = 32'd8;
        b = 32'd4;
        #1;
        check32(sum, 32'd12, "Adder: 8 + 4");
        check32(mux32_y, 32'd8, "32-bit MUX selects A");
        check32({27'd0, mux5_y}, 32'd8, "5-bit MUX selects A");
        b = 32'd12;
        select = 1;
        #1;
        check32(sum, 32'd20, "Adder follows input change without clock");
        check32(mux32_y, 32'd12, "32-bit MUX selects B without clock");
        check32({27'd0, mux5_y}, 32'd31, "5-bit MUX selects B without clock");

        // Full width and modular overflow.
        @(negedge clock);
        a = 32'hFFFFFFFF;
        b = 32'd1;
        select = 0;
        #1;
        check32(sum, 32'h00000000, "Adder wraps at 32-bit overflow");
        check32(mux32_y, 32'hFFFFFFFF, "MUX preserves all 32 bits");
        a = 32'h80000000;
        b = 32'h80000000;
        #1;
        check32(sum, 32'h00000000, "Adder discards carry beyond bit 31");

        // Sign-extension boundaries and representative values.
        @(negedge clock);
        immediate = 16'h0000; #1;
        check32(extended, 32'h00000000, "Sign extension: zero");
        immediate = 16'h0005; #1;
        check32(extended, 32'h00000005, "Sign extension: +5");
        immediate = 16'h7FFF; #1;
        check32(extended, 32'h00007FFF, "Sign extension: +32767");
        immediate = 16'h8000; #1;
        check32(extended, 32'hFFFF8000, "Sign extension: -32768");
        immediate = 16'hFFFB; #1;
        check32(extended, 32'hFFFFFFFB, "Sign extension: -5");
        immediate = 16'hFFFF; #1;
        check32(extended, 32'hFFFFFFFF, "Sign extension: -1");

        $display("ALL DATAPATH COMPONENT TESTS PASSED (%0d checks)", checks);
        #4;
        $finish;
    end
endmodule
