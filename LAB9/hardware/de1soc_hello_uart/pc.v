module pc #(
    parameter [31:0] RESET_VALUE = 32'h00400000
)(
    input clock,
    input reset,
    input [31:0] pc_next,
    output reg [31:0] pc_current
);

    always @(posedge clock) begin
        if (reset == 1'b1)
            pc_current <= RESET_VALUE;
        else
            pc_current <= pc_next;
    end

endmodule