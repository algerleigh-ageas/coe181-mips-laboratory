`timescale 1ns/1ps

module processor(
    input clock,
    input reset,
    input [7:0] serial_in,
    input serial_valid_in,
    input serial_ready_in,
    output [7:0] serial_out,
    output serial_rden_out,
    output serial_wren_out
);
    // Datapath wires
    wire [31:0] instruction;
    wire [31:0] pc_current;
    wire [31:0] pc_next;
    wire [31:0] pc_plus4;
    wire [31:0] branch_offset;
    wire [31:0] branch_target;
    wire branch_taken;
    wire [31:0] pc_after_branch;
    wire [31:0] jump_immediate_target;
    wire [31:0] jump_target;
    wire jump_taken;
    wire [4:0] rs, rt, rd;
    wire reg_dst;
    wire [15:0] immediate;
    wire [31:0] sign_extended_immediate;
    wire [31:0] zero_extended_immediate;
    wire [31:0] extended_immediate;
    wire imm_zero_ext;

    assign rs = instruction[25:21];
    assign rt = instruction[20:16];
    assign rd = instruction[15:11];
    assign immediate = instruction[15:0];

    wire [31:0] read_data1, read_data2;
    wire [4:0] write_addr;
    wire [4:0] normal_write_addr;
    wire link_to_ra, link_writeback;
    wire [31:0] prelink_write_data;
    wire [31:0] preshift_write_data;
    wire shift_writeback, shift_right_arith;
    wire [4:0] shamt;
    wire [31:0] logical_shift_data, shift_data;
    wire signed [31:0] shift_signed_operand, arithmetic_shift_data;
    assign shamt = instruction[10:6];
    assign shift_signed_operand = read_data2;
    assign logical_shift_data = read_data2 << shamt;
    // Keep the arithmetic expression signed before selecting its result.
    assign arithmetic_shift_data = shift_signed_operand >>> shamt;
    mux2 #(.WIDTH(32)) shift_direction_mux (
        .a(logical_shift_data), .b(arithmetic_shift_data),
        .select(shift_right_arith), .y(shift_data)
    );
    wire [31:0] write_data;
    wire reg_write;
    wire alu_src;
    wire [31:0] alu_operand_b;
    wire [5:0] alu_func;
    wire [31:0] alu_result;
    wire branch, jump;
    wire mem_read, mem_write;
    wire [1:0] mem_size;
    wire [31:0] memory_read_data;
    wire [31:0] load_data;
    wire load_unsigned;
    wire mem_to_reg;
    wire lui_writeback;
    wire [31:0] normal_write_data;
    wire [31:0] lui_data;
    assign lui_data = {immediate, 16'h0000};

    // Both immediate representations are calculated in parallel.
    sign_extender immediate_extender (
        .immediate(immediate),
        .extended(sign_extended_immediate)
    );

    zero_extender logical_immediate_extender (
        .immediate(immediate),
        .extended(zero_extended_immediate)
    );

    // Select the representation BEFORE the existing ALU source mux.
    mux2 #(.WIDTH(32)) immediate_extension_mux (
        .a(sign_extended_immediate),
        .b(zero_extended_immediate),
        .select(imm_zero_ext),
        .y(extended_immediate)
    );

    mux2 #(.WIDTH(5)) destination_mux (
        .a(rt), .b(rd), .select(reg_dst), .y(normal_write_addr)
    );

    // JAL uses register 31; JALR uses its encoded rd.
    mux2 #(.WIDTH(5)) link_destination_mux (
        .a(normal_write_addr), .b(5'd31),
        .select(link_to_ra), .y(write_addr)
    );

    mux2 #(.WIDTH(32)) alu_source_mux (
        .a(read_data2), .b(extended_immediate),
        .select(alu_src), .y(alu_operand_b)
    );

    register_file regfile (
        .clock(clock), .write_en(reg_write && !reset),
        .read_addr1(rs), .read_addr2(rt),
        .write_addr(write_addr), .write_data(write_data),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    pc #(.RESET_VALUE(32'h003FFFFC)) program_counter (
        .clock(clock), .reset(reset),
        .pc_next(pc_next), .pc_current(pc_current)
    );

    adder pc_adder (
        .a(pc_current), .b(32'h4), .sum(pc_plus4)
    );

    // Signed word displacement, relative to PC+4. Shift is wiring.
    assign branch_offset = {sign_extended_immediate[29:0], 2'b00};
    adder branch_adder (
        .a(pc_plus4), .b(branch_offset), .sum(branch_target)
    );

    // The inherited ALU qualifies Branch_out by its function code.
    assign branch_taken = !reset && branch;
    mux2 #(.WIDTH(32)) branch_pc_mux (
        .a(pc_plus4), .b(branch_target), .select(branch_taken), .y(pc_after_branch)
    );

    // J uses the upper nibble of PC+4 and the encoded word address.
    // JR uses the full source register value. Both have no delay slot.
    assign jump_immediate_target = {pc_plus4[31:28], instruction[25:0], 2'b00};
    mux2 #(.WIDTH(32)) jump_target_mux (
        .a(jump_immediate_target), .b(read_data1),
        .select(alu_func[0]), .y(jump_target)
    );
    assign jump_taken = !reset && jump;
    mux2 #(.WIDTH(32)) jump_pc_mux (
        .a(pc_after_branch), .b(jump_target),
        .select(jump_taken), .y(pc_next)
    );

    // Lab 9: 10 word-address bits = 1024 instructions (4 KiB).
    inst_rom #(
        .ADDR_WIDTH(10),
        .INIT_PROGRAM("benchmarks/nbhelloworld/nbhelloworld.inst_rom.memh")
    ) instruction_memory (
        .clock(clock), .reset(reset),
        .addr_in(pc_next), .data_out(instruction)
    );

    alu arithmetic_logic_unit (
        .Func_in(alu_func), .A_in(read_data1), .B_in(alu_operand_b),
        .O_out(alu_result), .Branch_out(branch), .Jump_out(jump)
    );

    data_memory #(
        .INIT_PROGRAM0("benchmarks/nbhelloworld/nbhelloworld.data_ram0.memh"),
        .INIT_PROGRAM1("benchmarks/nbhelloworld/nbhelloworld.data_ram1.memh"),
        .INIT_PROGRAM2("benchmarks/nbhelloworld/nbhelloworld.data_ram2.memh"),
        .INIT_PROGRAM3("benchmarks/nbhelloworld/nbhelloworld.data_ram3.memh")
    ) data_mem (
        .clock(clock), .reset(reset),
        .addr_in(alu_result), .writedata_in(read_data2),
        .re_in(mem_read), .we_in(mem_write), .size_in(mem_size),
        .readdata_out(memory_read_data),
        .serial_in(serial_in), .serial_ready_in(serial_ready_in),
        .serial_valid_in(serial_valid_in), .serial_out(serial_out),
        .serial_rden_out(serial_rden_out), .serial_wren_out(serial_wren_out)
    );

    // The memory returns an aligned word; extract the requested lane.
    load_extender load_data_extender (
        .word_in(memory_read_data), .byte_offset(alu_result[1:0]),
        .mem_size(mem_size), .load_unsigned(load_unsigned),
        .data_out(load_data)
    );

    mux2 #(.WIDTH(32)) write_back_mux (
        .a(alu_result), .b(load_data),
        .select(mem_to_reg), .y(normal_write_data)
    );

    // LUI bypasses both the ALU and data memory result.
    mux2 #(.WIDTH(32)) lui_writeback_mux (
        .a(normal_write_data), .b(lui_data),
        .select(lui_writeback), .y(prelink_write_data)
    );

    // Lab 9 has no delay slots: the return address is PC+4.
    mux2 #(.WIDTH(32)) link_writeback_mux (
        .a(prelink_write_data), .b(pc_plus4),
        .select(link_writeback), .y(preshift_write_data)
    );

    // Benchmark-only fixed shifts bypass the existing four writeback sources.
    mux2 #(.WIDTH(32)) shift_writeback_mux (
        .a(preshift_write_data), .b(shift_data),
        .select(shift_writeback), .y(write_data)
    );

    control control_unit (
        .instruction(instruction), .alu_src(alu_src), .alu_func(alu_func),
        .reg_dst(reg_dst), .mem_to_reg(mem_to_reg), .reg_write(reg_write),
        .mem_read(mem_read), .mem_write(mem_write),
        .imm_zero_ext(imm_zero_ext),
        .lui_writeback(lui_writeback),
        .mem_size(mem_size),
        .load_unsigned(load_unsigned),
        .link_writeback(link_writeback), .link_to_ra(link_to_ra),
        .shift_writeback(shift_writeback), .shift_right_arith(shift_right_arith)
    );
endmodule
