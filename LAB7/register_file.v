module register_file (
    input clock,
    input write_en,
    input [4:0] read_addr1,
    input [4:0] read_addr2,
    input [4:0] write_addr,
    input [31:0] write_data,
    output [31:0] read_data1,
    output [31:0] read_data2
);

    reg [31:0] registers [0:31];

    // Asynchronous reading
    assign read_data1 = (read_addr1 == 5'd0)
                        ? 32'd0
                        : registers[read_addr1];

    assign read_data2 = (read_addr2 == 5'd0)
                        ? 32'd0
                        : registers[read_addr2];

    // Synchronous writing
    always @(posedge clock) begin
        if ((write_en == 1'b1) && (write_addr != 5'd0))
            registers[write_addr] <= write_data;
    end

endmodule