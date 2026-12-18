`timescale 1ns/1ps

module zero_extender (
    input [15:0] immediate,
    output [31:0] extended
);
    assign extended = {16'h0000, immediate};
endmodule
