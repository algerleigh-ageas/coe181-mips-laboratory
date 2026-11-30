`timescale 1ns/1ps

module register_file_tb;
    reg clock, write_en;
    reg [4:0] read_addr1, read_addr2, write_addr;
    reg [31:0] write_data;
    wire [31:0] read_data1, read_data2;

    register_file dut (
        .clock(clock), .write_en(write_en),
        .read_addr1(read_addr1), .read_addr2(read_addr2),
        .write_addr(write_addr), .write_data(write_data),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    always #5 clock = ~clock;

    initial begin
        $dumpfile("register_file_tb.vcd");
        $dumpvars(0, register_file_tb);
        clock = 0;
        write_en = 0;
        read_addr1 = 0;
        read_addr2 = 0;
        write_addr = 0;
        write_data = 0;

        // TODO: write to two nonzero registers and read both.
        // TODO: change a read address between rising edges.
        // TODO: test write enable low and a write attempt to R0.
        // TODO: add checks for the expected outputs.
        // Drive write inputs away from the rising edge to avoid races.
        #100;
        $finish;
    end
endmodule
