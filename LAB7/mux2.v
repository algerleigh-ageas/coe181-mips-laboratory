// Question 2: parameterized two-input multiplexer.
module mux2 #(
    parameter WIDTH = 32
)(
    input [WIDTH-1:0] a,
    input [WIDTH-1:0] b,
    input select,
    output [WIDTH-1:0] y
);
    assign y = select ? b : a;
endmodule
