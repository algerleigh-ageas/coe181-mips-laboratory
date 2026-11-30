// Question 2: program counter. Interface is provisional.
module pc #(
    parameter [31:0] RESET_VALUE = 32'h00400000
)(
    input clock,
    input reset,
    input [31:0] pc_next,
    output reg [31:0] pc_current
);
    // TODO Q2: implement clocked PC update and reset.
    // Revisit reset timing in Lab 8 before program execution.
endmodule
