`timescale 1ns/1ps

module load_extender (
    input [31:0] word_in,
    input [1:0] byte_offset,
    input [1:0] mem_size,
    input load_unsigned,
    output reg [31:0] data_out
);
    reg [7:0] selected_byte;
    reg [15:0] selected_half;

    always @(*) begin
        // Little-endian byte lanes.
        case (byte_offset)
            2'b00: selected_byte = word_in[7:0];
            2'b01: selected_byte = word_in[15:8];
            2'b10: selected_byte = word_in[23:16];
            2'b11: selected_byte = word_in[31:24];
            default: selected_byte = 8'hxx;
        endcase

        // Halfword instructions require aligned addresses (offset 0 or 2).
        selected_half = byte_offset[1] ? word_in[31:16] : word_in[15:0];

        case (mem_size)
            2'b00: data_out = load_unsigned ? {24'h000000, selected_byte}
                                            : {{24{selected_byte[7]}}, selected_byte};
            2'b01: data_out = load_unsigned ? {16'h0000, selected_half}
                                            : {{16{selected_half[15]}}, selected_half};
            2'b11: data_out = word_in;
            default: data_out = 32'h00000000;
        endcase
    end
endmodule
