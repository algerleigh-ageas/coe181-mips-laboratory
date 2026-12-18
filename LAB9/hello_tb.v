`timescale 1ns/1ps

module hello_tb;

    reg clock = 1'b0;
    reg reset = 1'b1;

    wire [7:0] serial_out;
    wire serial_wren;
    wire serial_rden;

    integer duration;
    integer count = 0;

    reg [87:0] received = 0;

    // 50 MHz clock
    always #10 clock = ~clock;

    // release reset
    initial begin
        #200 reset = 1'b0;
    end

    // processor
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

    // capture serial output
    always @(posedge clock) begin
        if (!reset && serial_wren) begin

            received = {received[79:0], serial_out};
            count = count + 1;

            $display("[%0d ns] Serial: %c",
                     $time, serial_out);

        end
    end

    // simulation
    initial begin

        if (!$value$plusargs("duration=%d", duration))
            duration = 1000;

        if (duration == 5000)
            $dumpfile("hello_5us.vcd");
        else
            $dumpfile("hello_1us.vcd");

        $dumpvars(0, hello_tb);

        #duration;

        $display("================================");
        $display("Simulation: %0d ns", duration);
        $display("Expected: Hello World");
        $display("Actual  : %s", received);
        $display("Characters: %0d / 11", count);

        if (received === "Hello World" && count == 11)
            $display("Result: PASS");
        else
            $fatal(1, "Result: FAIL");

        $display("================================");

        $finish;

    end

endmodule