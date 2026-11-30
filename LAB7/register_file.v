// Question 1: MIPS general-purpose register file.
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

    // TODO Q1: two independent asynchronous read ports.
    // TODO Q1: write only on the rising edge when enabled.
    // TODO Q1: register zero must always read zero and ignore writes.
endmodule
