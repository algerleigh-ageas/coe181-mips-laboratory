`timescale 1ns/1ps
// Single-clock 64-byte FIFO and non-pipelined Avalon-MM host.
// No processor stall: bounded benchmark output fits the FIFO; overflow is sticky.
module mips_uart_tx (
    input wire clock, reset,
    input wire serial_wren,
    input wire [7:0] serial_byte,
    output reg overflow,
    output wire [6:0] queued,
    output wire chipselect, address, read_n, write_n,
    output wire [31:0] writedata,
    input wire [31:0] readdata,
    input wire waitrequest
);
    reg [7:0] fifo [0:63];
    reg [5:0] head, tail;
    reg [6:0] count;
    reg [4:0] startup;
    localparam IDLE=2'd0, POLL=2'd1, GAP=2'd2, WRITE=2'd3;
    reg [1:0] state;
    assign queued = count;
    assign chipselect = !reset && (state == POLL || state == WRITE);
    assign address = (state == POLL); // 1: control, 0: data
    assign read_n = !(chipselect && state == POLL);
    assign write_n = !(chipselect && state == WRITE);
    assign writedata = (state == WRITE) ? {24'b0, fifo[head]} : 32'b0;
    wire pop = chipselect && !write_n && !waitrequest;
    wire push = !reset && serial_wren && (count < 7'd64 || pop);
    always @(posedge clock) begin
        if (reset) begin
            head <= 0; tail <= 0; count <= 0; overflow <= 0;
            startup <= 0; state <= IDLE;
        end else begin
            if (serial_wren && !push) overflow <= 1'b1;
            if (push) begin fifo[tail] <= serial_byte; tail <= tail + 1'b1; end
            if (pop) head <= head + 1'b1;
            case ({push,pop})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase
            // Allow the generated IP reset synchronizer to release first.
            if (startup < 5'd16) startup <= startup + 1'b1;
            case (state)
                IDLE: if (startup == 5'd16 && count != 0) state <= POLL;
                POLL: if (!waitrequest) begin
                    if (readdata[31:16] != 0) state <= GAP;
                    else state <= IDLE;
                end
                GAP: state <= WRITE; // Idle bus cycle between read and write.
                WRITE: if (!waitrequest) state <= IDLE;
                default: state <= IDLE;
            endcase
        end
    end
endmodule
