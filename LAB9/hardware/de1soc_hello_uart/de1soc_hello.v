`timescale 1ns/1ps
// Serial output checker for the official branched Hello World benchmark.
// All state updates use the same 50 MHz clock as the processor.
module hello_output_checker (
    input clock, input reset,
    input serial_wren, input [7:0] serial_byte,
    output reg [7:0] last_byte,
    output reg passed, output reg failed
);
    reg [3:0] count;
    reg [10:0] ticks;
    function [7:0] expected_byte;
        input [3:0] index;
        begin
            case (index)
                4'd0: expected_byte = 8'h48;
                4'd1: expected_byte = 8'h65;
                4'd2: expected_byte = 8'h6c;
                4'd3: expected_byte = 8'h6c;
                4'd4: expected_byte = 8'h6f;
                4'd5: expected_byte = 8'h20;
                4'd6: expected_byte = 8'h57;
                4'd7: expected_byte = 8'h6f;
                4'd8: expected_byte = 8'h72;
                4'd9: expected_byte = 8'h6c;
                4'd10: expected_byte = 8'h64;
                4'd11: expected_byte = 8'h0a;
                default: expected_byte = 8'h00;
            endcase
        end
    endfunction
    wire bad_byte = serial_wren && ((count >= 4'd12) || (serial_byte != expected_byte(count)));
    always @(posedge clock) begin
        if (reset) begin
            count <= 4'd0;
            ticks <= 11'd0;
            last_byte <= 8'h00;
            passed <= 1'b0;
            failed <= 1'b0;
        end else if (!failed) begin
            if (ticks < 11'd1024) ticks <= ticks + 11'd1;
            if (serial_wren) begin
                last_byte <= serial_byte;
                if (!bad_byte) count <= count + 4'd1;
            end
            // Unexpected bytes also invalidate a previously asserted PASS.
            if (bad_byte) begin
                passed <= 1'b0;
                failed <= 1'b1;
            end else if (ticks == 11'd1023) begin
                // Evaluate the final permitted sample, including a byte arriving now.
                if (count == 4'd12 || (count == 4'd11 && serial_wren)) begin
                    passed <= 1'b1;
                end else begin
                    passed <= 1'b0;
                    failed <= 1'b1;
                end
            end
        end
    end
endmodule

module de1soc_hello (
    input CLOCK_50,
    input KEY0_N,
    output [9:0] LEDR
);
    // Assert reset on button press; release through two clocked stages.
    // Cyclone V register power-up initialization starts the core in reset.
    reg [1:0] reset_pipe = 2'b11;
    always @(posedge CLOCK_50 or negedge KEY0_N) begin
        if (!KEY0_N) reset_pipe <= 2'b11;
        else reset_pipe <= {reset_pipe[0], 1'b0};
    end
    wire reset = reset_pipe[1];
    wire [7:0] serial_byte;
    wire serial_wren, serial_rden;
    wire passed, failed;
    wire [7:0] last_byte;
    processor core (
        .clock(CLOCK_50), .reset(reset),
        .serial_in(8'h00), .serial_valid_in(1'b0), .serial_ready_in(1'b1),
        .serial_out(serial_byte), .serial_rden_out(serial_rden),
        .serial_wren_out(serial_wren)
    );
    hello_output_checker checker_inst (
        .clock(CLOCK_50), .reset(reset),
        .serial_wren(serial_wren), .serial_byte(serial_byte),
        .last_byte(last_byte), .passed(passed), .failed(failed)
    );
    assign LEDR = {failed, passed, last_byte};
endmodule
