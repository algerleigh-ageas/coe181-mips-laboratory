`timescale 1ns/1ps
module de1soc_fib_uart #(parameter integer DISPLAY_CYCLES = 50000000) (
    input CLOCK_50,
    input KEY0_N,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
    // Assert reset on button press; release through two clocked stages.
    // Cyclone V register power-up initialization starts the core in reset.
    reg [1:0] reset_pipe = 2'b11;
    always @(posedge CLOCK_50 or negedge KEY0_N) begin
        if (!KEY0_N) reset_pipe <= 2'b11;
        else reset_pipe <= {reset_pipe[0], 1'b0};
    end
    wire reset = reset_pipe[1];
    wire [7:0] serial_byte;
    wire serial_wren, serial_rden;
    wire passed, failed;
    wire [7:0] last_byte;
    processor core (
        .clock(CLOCK_50), .reset(reset),
        .serial_in(8'h00), .serial_valid_in(1'b0), .serial_ready_in(1'b1),
        .serial_out(serial_byte), .serial_rden_out(serial_rden),
        .serial_wren_out(serial_wren)
    );
    fib_output_checker checker_inst (
        .clock(CLOCK_50), .reset(reset),
        .serial_wren(serial_wren), .serial_byte(serial_byte),
        .last_byte(last_byte), .passed(passed), .failed(failed)
    );
    wire uart_cs, uart_addr, uart_rd_n, uart_wr_n, uart_wait, uart_irq;
    wire [31:0] uart_wdata, uart_rdata;
    wire overflow;
    wire [6:0] queued;
    mips_uart_tx tx (
        .clock(CLOCK_50), .reset(reset), .serial_wren(serial_wren),
        .serial_byte(serial_byte), .overflow(overflow), .queued(queued),
        .chipselect(uart_cs), .address(uart_addr), .read_n(uart_rd_n),
        .write_n(uart_wr_n), .writedata(uart_wdata),
        .readdata(uart_rdata), .waitrequest(uart_wait)
    );
    jtag_uart_system uart_ip (
        .clk_clk(CLOCK_50), .reset_reset_n(~reset),
        .jtag_uart_0_irq_irq(uart_irq), .uart_chipselect(uart_cs),
        .uart_address(uart_addr), .uart_read_n(uart_rd_n),
        .uart_readdata(uart_rdata), .uart_write_n(uart_wr_n),
        .uart_writedata(uart_wdata), .uart_waitrequest(uart_wait)
    );
    wire display_error, display_visible;
    wire [3:0] display_index, number_count;
    fib_hex_display #(.DISPLAY_CYCLES(DISPLAY_CYCLES)) display_inst (
        .clock(CLOCK_50), .reset(reset), .serial_wren(serial_wren),
        .serial_byte(serial_byte), .passed(passed), .failed(failed | overflow),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5),
        .parse_error(display_error), .visible(display_visible),
        .display_index(display_index), .number_count(number_count)
    );
    assign LEDR = {failed | overflow | display_error, passed & ~overflow & ~display_error, last_byte};
endmodule
