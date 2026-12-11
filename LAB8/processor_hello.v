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

    // datapath wires
    wire [31:0] instruction;
    wire [31:0] pc_current;
    wire [31:0] pc_next;
    wire [4:0] rs;
    wire [4:0] rt;
    wire [4:0] rd;
    wire reg_dst;
    wire [15:0] immediate;
    wire [31:0] extended_immediate;

    // instruction fields
    assign rs = instruction[25:21];
    assign rt = instruction[20:16];
    assign rd = instruction[15:11];
    assign immediate = instruction[15:0];

    // register signals
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [4:0] write_addr;
    wire [31:0] write_data;
    wire reg_write;

    // operand selection
    wire alu_src;
    wire [31:0] alu_operand_b;

    // alu signals
    wire [5:0] alu_func;
    wire [31:0] alu_result;
    wire branch;
    wire jump;

    // memory signals
    wire mem_read;
    wire mem_write;
    wire [31:0] memory_read_data;

    // write back signal
    wire mem_to_reg;

    // sign extension
    sign_extender immediate_extender (
        .immediate(immediate),
        .extended(extended_immediate)
    );

    // destination mux
    mux2 #(
        .WIDTH(5)
    ) destination_mux (
        .a(rt),
        .b(rd),
        .select(reg_dst),
        .y(write_addr)
    );

    // alu source mux
    mux2 #(
        .WIDTH(32)
    ) alu_source_mux (
        .a(read_data2),
        .b(extended_immediate),
        .select(alu_src),
        .y(alu_operand_b)
    );

    // register file
    register_file regfile (
        .clock(clock),
        .write_en(reg_write),
        .read_addr1(rs),
        .read_addr2(rt),
        .write_addr(write_addr),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // program counter
    pc #(
        .RESET_VALUE(32'h003FFFFC)
    ) program_counter (
        .clock(clock),
        .reset(reset),
        .pc_next(pc_next),
        .pc_current(pc_current)
    );

    // next address
    adder pc_adder (
        .a(pc_current),
        .b(32'h4),
        .sum(pc_next)
    );

    // instruction memory
    inst_rom #(
        .INIT_PROGRAM("benchmarks/nbhelloworld/nbhelloworld.inst_rom.memh")
    ) instruction_memory (
        .clock(clock),
        .reset(reset),
        .addr_in(pc_next),
        .data_out(instruction)
    );

    // alu operations
    alu arithmetic_logic_unit (
        .Func_in(alu_func),
        .A_in(read_data1),
        .B_in(alu_operand_b),
        .O_out(alu_result),
        .Branch_out(branch),
        .Jump_out(jump)
    );

    // data memory
    data_memory #(
        .INIT_PROGRAM0("benchmarks/nbhelloworld/nbhelloworld.data_ram0.memh"),
        .INIT_PROGRAM1("benchmarks/nbhelloworld/nbhelloworld.data_ram1.memh"),
        .INIT_PROGRAM2("benchmarks/nbhelloworld/nbhelloworld.data_ram2.memh"),
        .INIT_PROGRAM3("benchmarks/nbhelloworld/nbhelloworld.data_ram3.memh")
    ) data_mem (
        .clock(clock),
        .reset(reset),
        .addr_in(alu_result),
        .writedata_in(read_data2),
        .re_in(mem_read),
        .we_in(mem_write),
        .size_in(2'b11),
        .readdata_out(memory_read_data),
        .serial_in(serial_in),
        .serial_ready_in(serial_ready_in),
        .serial_valid_in(serial_valid_in),
        .serial_out(serial_out),
        .serial_rden_out(serial_rden_out),
        .serial_wren_out(serial_wren_out)
    );

    // write back mux
    mux2 #(
        .WIDTH(32)
    ) write_back_mux (
        .a(alu_result),
        .b(memory_read_data),
        .select(mem_to_reg),
        .y(write_data)
    );

    // control unit
    control control_unit (
        .instruction(instruction),
        .alu_src(alu_src),
        .alu_func(alu_func),
        .reg_dst(reg_dst),
        .mem_to_reg(mem_to_reg),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write)
    );

endmodule
