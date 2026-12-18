`timescale 1ns/1ps
// SIMULATION ONLY. Behavioral stand-in for the exact exported IP ports.
// No actual JTAG implementation; never include in Quartus synthesis.
module jtag_uart_system (
    input wire clk_clk, reset_reset_n,
    output wire jtag_uart_0_irq_irq,
    input wire uart_chipselect, uart_address, uart_read_n,
    output wire [31:0] uart_readdata,
    input wire uart_write_n,
    input wire [31:0] uart_writedata,
    output wire uart_waitrequest
);
    integer ticks, received, read_stalls, write_stalls, zero_reads;
    reg [7:0] bytes[0:63];
    reg held;
    reg [35:0] previous;
    wire [35:0] req = {uart_chipselect,uart_address,uart_read_n,uart_write_n,uart_writedata};
    // First simulate no FIFO space until after the CPU has finished producing text.
    assign uart_readdata = (ticks < 9000) ? 32'h00000000 : 32'h00400000;
    assign uart_waitrequest = !uart_chipselect || ticks[1:0] != 2'b11;
    assign jtag_uart_0_irq_irq = 1'b0;
    always @(posedge clk_clk) begin
        if (!reset_reset_n) begin
            ticks=0; received=0; read_stalls=0; write_stalls=0; zero_reads=0;
            held=0; previous=0;
        end else begin
            if (held && req !== previous) $fatal(1,"Avalon request changed under waitrequest");
            held = uart_chipselect && uart_waitrequest;
            previous = req;
            if (uart_chipselect) begin
                if (uart_read_n == uart_write_n) $fatal(1,"Invalid Avalon request");
                if (!uart_read_n && !uart_address) $fatal(1,"Wrong read address");
                if (!uart_write_n && uart_address) $fatal(1,"Wrong write address");
                if (uart_waitrequest) begin
                    if (!uart_read_n) read_stalls=read_stalls+1;
                    if (!uart_write_n) write_stalls=write_stalls+1;
                end else if (!uart_read_n) begin
                    if (ticks < 9000) zero_reads=zero_reads+1;
                end else begin
                    if (ticks < 9000) $fatal(1,"Write with zero WSPACE");
                    if (received >= 64) $fatal(1,"Too many bytes");
                    if (uart_writedata[31:8] !== 0) $fatal(1,"Nonzero upper write bits");
                    bytes[received]=uart_writedata[7:0];
                    received=received+1;
                    $write("%c", uart_writedata[7:0]);
                end
            end
            // Nonblocking tick avoids changing waitrequest at the sampling edge.
            ticks <= ticks+1;
        end
    end
endmodule
