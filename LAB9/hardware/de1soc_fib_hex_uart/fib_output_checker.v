`timescale 1ns/1ps
// Monitor actual serial output, independently of the JTAG UART transport.
module fib_output_checker (
    input clock, reset, serial_wren,
    input [7:0] serial_byte,
    output reg [7:0] last_byte,
    output reg passed, failed
);
    reg [4:0] count;
    reg [13:0] ticks;
    function [7:0] expected_byte;
        input [4:0] index;
        begin
            case (index)
                5'd0: expected_byte = 8'h53;
                5'd1: expected_byte = 8'h0a;
                5'd2: expected_byte = 8'h30;
                5'd3: expected_byte = 8'h0a;
                5'd4: expected_byte = 8'h31;
                5'd5: expected_byte = 8'h0a;
                5'd6: expected_byte = 8'h31;
                5'd7: expected_byte = 8'h0a;
                5'd8: expected_byte = 8'h32;
                5'd9: expected_byte = 8'h0a;
                5'd10: expected_byte = 8'h33;
                5'd11: expected_byte = 8'h0a;
                5'd12: expected_byte = 8'h35;
                5'd13: expected_byte = 8'h0a;
                5'd14: expected_byte = 8'h38;
                5'd15: expected_byte = 8'h0a;
                5'd16: expected_byte = 8'h31;
                5'd17: expected_byte = 8'h33;
                5'd18: expected_byte = 8'h0a;
                5'd19: expected_byte = 8'h32;
                5'd20: expected_byte = 8'h31;
                5'd21: expected_byte = 8'h0a;
                5'd22: expected_byte = 8'h33;
                5'd23: expected_byte = 8'h34;
                5'd24: expected_byte = 8'h0a;
                5'd25: expected_byte = 8'h45;
                5'd26: expected_byte = 8'h0a;
                default: expected_byte = 8'h00;
            endcase
        end
    endfunction
    wire bad_byte = serial_wren && ((count >= 5'd27) || (serial_byte != expected_byte(count)));
    always @(posedge clock) begin
        if (reset) begin
            count <= 0; ticks <= 0; last_byte <= 0; passed <= 0; failed <= 0;
        end else if (!failed) begin
            if (ticks < 14'd8192) ticks <= ticks + 1'b1;
            if (serial_wren) begin
                last_byte <= serial_byte;
                if (!bad_byte) count <= count + 1'b1;
            end
            if (bad_byte) begin passed <= 0; failed <= 1; end
            else if (ticks == 14'd8191) begin
                if (count == 5'd27 || (count == 5'd26 && serial_wren)) passed <= 1;
                else begin passed <= 0; failed <= 1; end
            end
        end
    end
endmodule
