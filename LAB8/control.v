`timescale 1ns/1ps

module control(
    input [31:0] instruction,

    // control outputs
    output reg alu_src,
    output reg [5:0] alu_func,
    output reg reg_dst,
    output reg mem_to_reg,
    output reg reg_write,
    output reg mem_read,
    output reg mem_write
);

    // instruction decoding
    wire [5:0] opcode;
    wire [5:0] funct;

    assign opcode = instruction[31:26];
    assign funct = instruction[5:0];

    always @(*) begin

        // default values
        alu_src    = 1'b0;
        alu_func   = 6'b100000;
        reg_dst    = 1'b0;
        mem_to_reg = 1'b0;
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;

        case (opcode)

            // r-type instructions
            6'b000000: begin
                case (funct)

                    6'b100000, // add
                    6'b100010, // sub
                    6'b100100, // and
                    6'b100101, // or
                    6'b100110, // xor
                    6'b100111: // nor
                    begin
                        reg_dst   = 1'b1;
                        reg_write = 1'b1;
                        alu_func  = funct;
                    end

                    default: begin
                        reg_write = 1'b0;
                    end

                endcase
            end

            // addi
            6'b001000: begin
                alu_src   = 1'b1;
                alu_func  = 6'b100000;
                reg_write = 1'b1;
            end

            // lw
            6'b100011: begin
                alu_src    = 1'b1;
                alu_func   = 6'b100000;
                mem_to_reg = 1'b1;
                reg_write  = 1'b1;
                mem_read   = 1'b1;
            end

            // sw
            6'b101011: begin
                alu_src   = 1'b1;
                alu_func  = 6'b100000;
                mem_write = 1'b1;
            end

            default: begin
                reg_write = 1'b0;
                mem_write = 1'b0;
            end

        endcase
    end

endmodule