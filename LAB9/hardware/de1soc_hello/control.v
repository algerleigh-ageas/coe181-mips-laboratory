`timescale 1ns/1ps

module control(
    input [31:0] instruction,
    output reg alu_src,
    output reg [5:0] alu_func,
    output reg reg_dst,
    output reg mem_to_reg,
    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg imm_zero_ext,
    output reg lui_writeback,
    output reg [1:0] mem_size,
    output reg load_unsigned,
    output reg link_writeback,
    output reg link_to_ra,
    output reg shift_writeback,
    output reg shift_right_arith
);
    wire [5:0] opcode;
    wire [5:0] funct;
    assign opcode = instruction[31:26];
    assign funct  = instruction[5:0];

    always @(*) begin
        alu_src      = 1'b0;
        alu_func     = 6'b100000;
        reg_dst      = 1'b0;
        mem_to_reg   = 1'b0;
        reg_write    = 1'b0;
        mem_read     = 1'b0;
        mem_write    = 1'b0;
        imm_zero_ext = 1'b0; // Signed extension is the default.
        lui_writeback = 1'b0;
        mem_size      = 2'b11; // Default: aligned word access.
        load_unsigned = 1'b0;
        link_writeback = 1'b0;
        link_to_ra = 1'b0;
        shift_writeback = 1'b0;
        shift_right_arith = 1'b0;

        case (opcode)
            6'b000000: begin // R-type
                case (funct)
                    6'b000000: begin // SLL; retain all-zero NOP behavior
                        if (instruction[25:21] == 5'b0 && instruction != 32'b0) begin
                            reg_dst = 1'b1;
                            reg_write = 1'b1;
                            shift_writeback = 1'b1;
                        end
                    end
                    6'b000011: begin // SRA (canonical rs = 0)
                        if (instruction[25:21] == 5'b0) begin
                            reg_dst = 1'b1;
                            reg_write = 1'b1;
                            shift_writeback = 1'b1;
                            shift_right_arith = 1'b1;
                        end
                    end
                    6'b100000, // ADD
                    6'b100001, // ADDU
                    6'b100010, // SUB
                    6'b100011, // SUBU
                    6'b100100, // AND
                    6'b100101, // OR
                    6'b100110, // XOR
                    6'b100111, // NOR
                    6'b101010, // SLT
                    6'b101011: begin // SLTU
                        reg_dst   = 1'b1;
                        reg_write = 1'b1;
                        alu_func  = funct;
                    end
                    6'b001000: begin // JR (canonical encoding)
                        if (instruction[20:6] == 15'b0)
                            alu_func = 6'b111011;
                    end
                    6'b001001: begin // JALR: rt and shamt must be zero
                        if (instruction[20:16] == 5'b0 && instruction[10:6] == 5'b0) begin
                            alu_func = 6'b111011;
                            reg_dst = 1'b1;
                            reg_write = 1'b1;
                            link_writeback = 1'b1;
                        end
                    end
                    default: begin end
                endcase
            end
            6'b001000: begin // ADDI
                alu_src   = 1'b1;
                alu_func  = 6'b100000;
                reg_write = 1'b1;
            end
            6'b001001: begin // ADDIU: still sign-extended
                alu_src   = 1'b1;
                alu_func  = 6'b100001;
                reg_write = 1'b1;
            end
            6'b001100: begin // ANDI
                alu_src      = 1'b1;
                alu_func     = 6'b100100;
                reg_write    = 1'b1;
                imm_zero_ext = 1'b1;
            end
            6'b001101: begin // ORI
                alu_src      = 1'b1;
                alu_func     = 6'b100101;
                reg_write    = 1'b1;
                imm_zero_ext = 1'b1;
            end
            6'b001110: begin // XORI
                alu_src      = 1'b1;
                alu_func     = 6'b100110;
                reg_write    = 1'b1;
                imm_zero_ext = 1'b1;
            end
            6'b001111: begin // LUI
                // The result bypasses the ALU and normal writeback mux.
                // Keep the standard immediate operand selected.
                alu_src       = 1'b1;
                reg_write     = 1'b1;
                lui_writeback = 1'b1;
            end
            6'b000001: begin // REGIMM: rt selects signed branch
                case (instruction[20:16])
                    5'b00000: alu_func = 6'b111000; // BLTZ
                    5'b00001: alu_func = 6'b111001; // BGEZ
                    default: begin end // Other REGIMM encodings unsupported.
                endcase
            end
            6'b000110: begin // BLEZ: rt must be zero
                if (instruction[20:16] == 5'b00000)
                    alu_func = 6'b111110;
            end
            6'b000111: begin // BGTZ: rt must be zero
                if (instruction[20:16] == 5'b00000)
                    alu_func = 6'b111111;
            end
            6'b000010: begin // J
                alu_func = 6'b111010;
            end
            6'b000011: begin // JAL
                alu_func = 6'b111010;
                reg_write = 1'b1;
                link_writeback = 1'b1;
                link_to_ra = 1'b1;
            end
            6'b000100: begin // BEQ: compare two registers
                alu_func = 6'b111100;
            end
            6'b000101: begin // BNE: compare two registers
                alu_func = 6'b111101;
            end
            6'b100000: begin // LB
                alu_src       = 1'b1;
                alu_func      = 6'b100000;
                mem_to_reg    = 1'b1;
                reg_write     = 1'b1;
                mem_read      = 1'b1;
                mem_size      = 2'b00;
                load_unsigned = 1'b0;
            end
            6'b100001: begin // LH
                alu_src       = 1'b1;
                alu_func      = 6'b100000;
                mem_to_reg    = 1'b1;
                reg_write     = 1'b1;
                mem_read      = 1'b1;
                mem_size      = 2'b01;
                load_unsigned = 1'b0;
            end
            6'b100100: begin // LBU
                alu_src       = 1'b1;
                alu_func      = 6'b100000;
                mem_to_reg    = 1'b1;
                reg_write     = 1'b1;
                mem_read      = 1'b1;
                mem_size      = 2'b00;
                load_unsigned = 1'b1;
            end
            6'b100101: begin // LHU
                alu_src       = 1'b1;
                alu_func      = 6'b100000;
                mem_to_reg    = 1'b1;
                reg_write     = 1'b1;
                mem_read      = 1'b1;
                mem_size      = 2'b01;
                load_unsigned = 1'b1;
            end
            6'b100011: begin // LW
                alu_src    = 1'b1;
                alu_func   = 6'b100000;
                mem_to_reg = 1'b1;
                reg_write  = 1'b1;
                mem_read   = 1'b1;
            end
            6'b101000: begin // SB
                alu_src   = 1'b1;
                alu_func  = 6'b100000;
                mem_write = 1'b1;
                mem_size  = 2'b00;
            end
            6'b101001: begin // SH
                alu_src   = 1'b1;
                alu_func  = 6'b100000;
                mem_write = 1'b1;
                mem_size  = 2'b01;
            end
            6'b101011: begin // SW
                alu_src   = 1'b1;
                alu_func  = 6'b100000;
                mem_write = 1'b1;
            end
            default: begin end // No writes for unsupported instructions.
        endcase
    end
endmodule
