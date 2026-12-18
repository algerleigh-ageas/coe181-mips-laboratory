`timescale 1ns/1ps
// Capture decimal ASCII lines as packed BCD, then replay the captured values.
// Neither a Fibonacci generator nor an expected-number lookup is used here.
module fib_hex_display #(parameter integer DISPLAY_CYCLES = 50000000) (
    input wire clock, reset, serial_wren,
    input wire [7:0] serial_byte,
    input wire passed, failed,
    output reg [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    output reg parse_error,
    output reg visible,
    output reg [3:0] display_index,
    output reg [3:0] number_count
);
    localparam WAIT_S=0, WAIT_START_LF=1, NUMBERS=2, WAIT_END_LF=3, DONE=4;
    reg [2:0] state;
    reg [23:0] values [0:9];
    reg [23:0] digits;
    reg [2:0] digit_count;
    reg [25:0] timer;
    wire [23:0] current_value = values[display_index];
    wire [3:0] ascii_digit = serial_byte[3:0]; // ASCII '0' through '9'
    function [6:0] seg;
        input [3:0] n;
        begin
            case(n)
                0: seg=7'h40; 1: seg=7'h79; 2: seg=7'h24; 3: seg=7'h30;
                4: seg=7'h19; 5: seg=7'h12; 6: seg=7'h02; 7: seg=7'h78;
                8: seg=7'h00; 9: seg=7'h10; default: seg=7'h7f;
            endcase
        end
    endfunction
    always @(posedge clock) begin
        if (reset) begin
            state<=WAIT_S; digits<=0; digit_count<=0; number_count<=0;
            parse_error<=0; visible<=0; display_index<=0; timer<=0;
        end else begin
            if (serial_wren && !parse_error) begin
                case(state)
                    WAIT_S: if(serial_byte==8'h53) state<=WAIT_START_LF; else parse_error<=1;
                    WAIT_START_LF: if(serial_byte==8'h0a) state<=NUMBERS; else parse_error<=1;
                    NUMBERS: begin
                        if(serial_byte>=8'h30 && serial_byte<=8'h39) begin
                            if(digit_count==6 || number_count>=10) parse_error<=1;
                            else begin digits<={digits[19:0],ascii_digit}; digit_count<=digit_count+1'b1; end
                        end else if(serial_byte==8'h0a && digit_count!=0 && number_count<10) begin
                            values[number_count]<=digits; number_count<=number_count+1'b1;
                            digits<=0; digit_count<=0;
                        end else if(serial_byte==8'h45 && digit_count==0 && number_count==10) state<=WAIT_END_LF;
                        else parse_error<=1;
                    end
                    WAIT_END_LF: if(serial_byte==8'h0a) state<=DONE; else parse_error<=1;
                    default: parse_error<=1; // no bytes after final newline
                endcase
            end
            if (failed || parse_error) begin visible<=0; timer<=0; end
            else if (!visible && passed && state==DONE && number_count==10) begin
                visible<=1; display_index<=0; timer<=0;
            end else if (visible && display_index<9) begin
                if (timer==DISPLAY_CYCLES-1) begin timer<=0; display_index<=display_index+1'b1; end
                else timer<=timer+1'b1;
            end
        end
    end
    always @* begin
        HEX0=7'h7f; HEX1=7'h7f; HEX2=7'h7f; HEX3=7'h7f; HEX4=7'h7f; HEX5=7'h7f;
        if(visible && !parse_error && !failed && !reset) begin
            HEX0=seg(current_value[3:0]);
            if(current_value[23:4]!=0) HEX1=seg(current_value[7:4]);
            if(current_value[23:8]!=0) HEX2=seg(current_value[11:8]);
            if(current_value[23:12]!=0) HEX3=seg(current_value[15:12]);
            if(current_value[23:16]!=0) HEX4=seg(current_value[19:16]);
            if(current_value[23:20]!=0) HEX5=seg(current_value[23:20]);
        end
    end
endmodule
