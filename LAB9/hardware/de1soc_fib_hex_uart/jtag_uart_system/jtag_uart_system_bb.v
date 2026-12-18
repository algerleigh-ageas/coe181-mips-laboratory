
module jtag_uart_system (
	clk_clk,
	reset_reset_n,
	uart_chipselect,
	uart_address,
	uart_read_n,
	uart_readdata,
	uart_write_n,
	uart_writedata,
	uart_waitrequest,
	jtag_uart_0_irq_irq);	

	input		clk_clk;
	input		reset_reset_n;
	input		uart_chipselect;
	input		uart_address;
	input		uart_read_n;
	output	[31:0]	uart_readdata;
	input		uart_write_n;
	input	[31:0]	uart_writedata;
	output		uart_waitrequest;
	output		jtag_uart_0_irq_irq;
endmodule
