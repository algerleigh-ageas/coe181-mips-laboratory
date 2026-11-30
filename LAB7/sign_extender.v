module sign_extender (
    input [15:0] immediate,
    output [31:0] extended
);

    wire [15:0] mask;

    assign mask = (immediate[15] == 1'b1)
                  ? 16'hFFFF
                  : 16'h0000;

    assign extended = {mask, immediate};

endmodule