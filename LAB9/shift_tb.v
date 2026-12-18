`timescale 1ns/1ps
module shift_tb;
    localparam N = 274;
    reg clock=0, reset=1;
    wire [7:0] serial_out;
    wire serial_rden, serial_wren;
    integer i, passed=0, failed=0;
    reg [31:0] program_words [0:N];
    reg expected_rw [0:N-1];
    reg [1:0] expected_mode [0:N-1];
    reg [4:0] expected_dest [0:N-1];
    reg [31:0] expected_wb [0:N-1];
    reg [31:0] expected_src [0:N-1];
    reg [639:0] descriptions [0:N-1];
    reg ok;
    always #10 clock=~clock;
    processor dut (.clock(clock),.reset(reset),.serial_in(8'b0),
        .serial_valid_in(1'b0),.serial_ready_in(1'b1),.serial_out(serial_out),
        .serial_rden_out(serial_rden),.serial_wren_out(serial_wren));
    task vector(input integer idx, input [31:0] inst, input reg rw,
        input [1:0] mode, input [4:0] dest, input [31:0] wb,
        input [31:0] src, input [639:0] name);
        begin
            program_words[idx]=inst;
            dut.instruction_memory.rom[idx]={inst[7:0],inst[15:8],inst[23:16],inst[31:24]};
            expected_rw[idx]=rw; expected_mode[idx]=mode; expected_dest[idx]=dest;
            expected_wb[idx]=wb; expected_src[idx]=src; descriptions[idx]=name;
        end
    endtask
    initial begin
        $dumpfile("shift_tb.vcd"); $dumpvars(0,shift_tb);
        #1;
        for (i=0;i<1024;i=i+1) dut.instruction_memory.rom[i]=32'b0;
        program_words[N]=32'b0;
        vector(0,32'h3C088000,1'b1,2'd0,5'd8,32'h80000000,32'h00000000,"Pattern 80000080 upper");
        vector(1,32'h35080080,1'b1,2'd0,5'd8,32'h80000080,32'h00000000,"Pattern 80000080 lower");
        vector(2,32'h00084800,1'b1,2'd1,5'd9,32'h80000080,32'h80000080,"SLL 80000080 by 0");
        vector(3,32'h00085003,1'b1,2'd2,5'd10,32'h80000080,32'h80000080,"SRA 80000080 by 0");
        vector(4,32'h00084840,1'b1,2'd1,5'd9,32'h00000100,32'h80000080,"SLL 80000080 by 1");
        vector(5,32'h00085043,1'b1,2'd2,5'd10,32'hC0000040,32'h80000080,"SRA 80000080 by 1");
        vector(6,32'h00084880,1'b1,2'd1,5'd9,32'h00000200,32'h80000080,"SLL 80000080 by 2");
        vector(7,32'h00085083,1'b1,2'd2,5'd10,32'hE0000020,32'h80000080,"SRA 80000080 by 2");
        vector(8,32'h000848C0,1'b1,2'd1,5'd9,32'h00000400,32'h80000080,"SLL 80000080 by 3");
        vector(9,32'h000850C3,1'b1,2'd2,5'd10,32'hF0000010,32'h80000080,"SRA 80000080 by 3");
        vector(10,32'h00084900,1'b1,2'd1,5'd9,32'h00000800,32'h80000080,"SLL 80000080 by 4");
        vector(11,32'h00085103,1'b1,2'd2,5'd10,32'hF8000008,32'h80000080,"SRA 80000080 by 4");
        vector(12,32'h00084940,1'b1,2'd1,5'd9,32'h00001000,32'h80000080,"SLL 80000080 by 5");
        vector(13,32'h00085143,1'b1,2'd2,5'd10,32'hFC000004,32'h80000080,"SRA 80000080 by 5");
        vector(14,32'h00084980,1'b1,2'd1,5'd9,32'h00002000,32'h80000080,"SLL 80000080 by 6");
        vector(15,32'h00085183,1'b1,2'd2,5'd10,32'hFE000002,32'h80000080,"SRA 80000080 by 6");
        vector(16,32'h000849C0,1'b1,2'd1,5'd9,32'h00004000,32'h80000080,"SLL 80000080 by 7");
        vector(17,32'h000851C3,1'b1,2'd2,5'd10,32'hFF000001,32'h80000080,"SRA 80000080 by 7");
        vector(18,32'h00084A00,1'b1,2'd1,5'd9,32'h00008000,32'h80000080,"SLL 80000080 by 8");
        vector(19,32'h00085203,1'b1,2'd2,5'd10,32'hFF800000,32'h80000080,"SRA 80000080 by 8");
        vector(20,32'h00084A40,1'b1,2'd1,5'd9,32'h00010000,32'h80000080,"SLL 80000080 by 9");
        vector(21,32'h00085243,1'b1,2'd2,5'd10,32'hFFC00000,32'h80000080,"SRA 80000080 by 9");
        vector(22,32'h00084A80,1'b1,2'd1,5'd9,32'h00020000,32'h80000080,"SLL 80000080 by 10");
        vector(23,32'h00085283,1'b1,2'd2,5'd10,32'hFFE00000,32'h80000080,"SRA 80000080 by 10");
        vector(24,32'h00084AC0,1'b1,2'd1,5'd9,32'h00040000,32'h80000080,"SLL 80000080 by 11");
        vector(25,32'h000852C3,1'b1,2'd2,5'd10,32'hFFF00000,32'h80000080,"SRA 80000080 by 11");
        vector(26,32'h00084B00,1'b1,2'd1,5'd9,32'h00080000,32'h80000080,"SLL 80000080 by 12");
        vector(27,32'h00085303,1'b1,2'd2,5'd10,32'hFFF80000,32'h80000080,"SRA 80000080 by 12");
        vector(28,32'h00084B40,1'b1,2'd1,5'd9,32'h00100000,32'h80000080,"SLL 80000080 by 13");
        vector(29,32'h00085343,1'b1,2'd2,5'd10,32'hFFFC0000,32'h80000080,"SRA 80000080 by 13");
        vector(30,32'h00084B80,1'b1,2'd1,5'd9,32'h00200000,32'h80000080,"SLL 80000080 by 14");
        vector(31,32'h00085383,1'b1,2'd2,5'd10,32'hFFFE0000,32'h80000080,"SRA 80000080 by 14");
        vector(32,32'h00084BC0,1'b1,2'd1,5'd9,32'h00400000,32'h80000080,"SLL 80000080 by 15");
        vector(33,32'h000853C3,1'b1,2'd2,5'd10,32'hFFFF0000,32'h80000080,"SRA 80000080 by 15");
        vector(34,32'h00084C00,1'b1,2'd1,5'd9,32'h00800000,32'h80000080,"SLL 80000080 by 16");
        vector(35,32'h00085403,1'b1,2'd2,5'd10,32'hFFFF8000,32'h80000080,"SRA 80000080 by 16");
        vector(36,32'h00084C40,1'b1,2'd1,5'd9,32'h01000000,32'h80000080,"SLL 80000080 by 17");
        vector(37,32'h00085443,1'b1,2'd2,5'd10,32'hFFFFC000,32'h80000080,"SRA 80000080 by 17");
        vector(38,32'h00084C80,1'b1,2'd1,5'd9,32'h02000000,32'h80000080,"SLL 80000080 by 18");
        vector(39,32'h00085483,1'b1,2'd2,5'd10,32'hFFFFE000,32'h80000080,"SRA 80000080 by 18");
        vector(40,32'h00084CC0,1'b1,2'd1,5'd9,32'h04000000,32'h80000080,"SLL 80000080 by 19");
        vector(41,32'h000854C3,1'b1,2'd2,5'd10,32'hFFFFF000,32'h80000080,"SRA 80000080 by 19");
        vector(42,32'h00084D00,1'b1,2'd1,5'd9,32'h08000000,32'h80000080,"SLL 80000080 by 20");
        vector(43,32'h00085503,1'b1,2'd2,5'd10,32'hFFFFF800,32'h80000080,"SRA 80000080 by 20");
        vector(44,32'h00084D40,1'b1,2'd1,5'd9,32'h10000000,32'h80000080,"SLL 80000080 by 21");
        vector(45,32'h00085543,1'b1,2'd2,5'd10,32'hFFFFFC00,32'h80000080,"SRA 80000080 by 21");
        vector(46,32'h00084D80,1'b1,2'd1,5'd9,32'h20000000,32'h80000080,"SLL 80000080 by 22");
        vector(47,32'h00085583,1'b1,2'd2,5'd10,32'hFFFFFE00,32'h80000080,"SRA 80000080 by 22");
        vector(48,32'h00084DC0,1'b1,2'd1,5'd9,32'h40000000,32'h80000080,"SLL 80000080 by 23");
        vector(49,32'h000855C3,1'b1,2'd2,5'd10,32'hFFFFFF00,32'h80000080,"SRA 80000080 by 23");
        vector(50,32'h00084E00,1'b1,2'd1,5'd9,32'h80000000,32'h80000080,"SLL 80000080 by 24");
        vector(51,32'h00085603,1'b1,2'd2,5'd10,32'hFFFFFF80,32'h80000080,"SRA 80000080 by 24");
        vector(52,32'h00084E40,1'b1,2'd1,5'd9,32'h00000000,32'h80000080,"SLL 80000080 by 25");
        vector(53,32'h00085643,1'b1,2'd2,5'd10,32'hFFFFFFC0,32'h80000080,"SRA 80000080 by 25");
        vector(54,32'h00084E80,1'b1,2'd1,5'd9,32'h00000000,32'h80000080,"SLL 80000080 by 26");
        vector(55,32'h00085683,1'b1,2'd2,5'd10,32'hFFFFFFE0,32'h80000080,"SRA 80000080 by 26");
        vector(56,32'h00084EC0,1'b1,2'd1,5'd9,32'h00000000,32'h80000080,"SLL 80000080 by 27");
        vector(57,32'h000856C3,1'b1,2'd2,5'd10,32'hFFFFFFF0,32'h80000080,"SRA 80000080 by 27");
        vector(58,32'h00084F00,1'b1,2'd1,5'd9,32'h00000000,32'h80000080,"SLL 80000080 by 28");
        vector(59,32'h00085703,1'b1,2'd2,5'd10,32'hFFFFFFF8,32'h80000080,"SRA 80000080 by 28");
        vector(60,32'h00084F40,1'b1,2'd1,5'd9,32'h00000000,32'h80000080,"SLL 80000080 by 29");
        vector(61,32'h00085743,1'b1,2'd2,5'd10,32'hFFFFFFFC,32'h80000080,"SRA 80000080 by 29");
        vector(62,32'h00084F80,1'b1,2'd1,5'd9,32'h00000000,32'h80000080,"SLL 80000080 by 30");
        vector(63,32'h00085783,1'b1,2'd2,5'd10,32'hFFFFFFFE,32'h80000080,"SRA 80000080 by 30");
        vector(64,32'h00084FC0,1'b1,2'd1,5'd9,32'h00000000,32'h80000080,"SLL 80000080 by 31");
        vector(65,32'h000857C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'h80000080,"SRA 80000080 by 31");
        vector(66,32'h3C087FFF,1'b1,2'd0,5'd8,32'h7FFF0000,32'h00000000,"Pattern 7FFFFFFF upper");
        vector(67,32'h3508FFFF,1'b1,2'd0,5'd8,32'h7FFFFFFF,32'h00000000,"Pattern 7FFFFFFF lower");
        vector(68,32'h00084800,1'b1,2'd1,5'd9,32'h7FFFFFFF,32'h7FFFFFFF,"SLL 7FFFFFFF by 0");
        vector(69,32'h00085003,1'b1,2'd2,5'd10,32'h7FFFFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 0");
        vector(70,32'h00084840,1'b1,2'd1,5'd9,32'hFFFFFFFE,32'h7FFFFFFF,"SLL 7FFFFFFF by 1");
        vector(71,32'h00085043,1'b1,2'd2,5'd10,32'h3FFFFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 1");
        vector(72,32'h00084880,1'b1,2'd1,5'd9,32'hFFFFFFFC,32'h7FFFFFFF,"SLL 7FFFFFFF by 2");
        vector(73,32'h00085083,1'b1,2'd2,5'd10,32'h1FFFFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 2");
        vector(74,32'h000848C0,1'b1,2'd1,5'd9,32'hFFFFFFF8,32'h7FFFFFFF,"SLL 7FFFFFFF by 3");
        vector(75,32'h000850C3,1'b1,2'd2,5'd10,32'h0FFFFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 3");
        vector(76,32'h00084900,1'b1,2'd1,5'd9,32'hFFFFFFF0,32'h7FFFFFFF,"SLL 7FFFFFFF by 4");
        vector(77,32'h00085103,1'b1,2'd2,5'd10,32'h07FFFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 4");
        vector(78,32'h00084940,1'b1,2'd1,5'd9,32'hFFFFFFE0,32'h7FFFFFFF,"SLL 7FFFFFFF by 5");
        vector(79,32'h00085143,1'b1,2'd2,5'd10,32'h03FFFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 5");
        vector(80,32'h00084980,1'b1,2'd1,5'd9,32'hFFFFFFC0,32'h7FFFFFFF,"SLL 7FFFFFFF by 6");
        vector(81,32'h00085183,1'b1,2'd2,5'd10,32'h01FFFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 6");
        vector(82,32'h000849C0,1'b1,2'd1,5'd9,32'hFFFFFF80,32'h7FFFFFFF,"SLL 7FFFFFFF by 7");
        vector(83,32'h000851C3,1'b1,2'd2,5'd10,32'h00FFFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 7");
        vector(84,32'h00084A00,1'b1,2'd1,5'd9,32'hFFFFFF00,32'h7FFFFFFF,"SLL 7FFFFFFF by 8");
        vector(85,32'h00085203,1'b1,2'd2,5'd10,32'h007FFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 8");
        vector(86,32'h00084A40,1'b1,2'd1,5'd9,32'hFFFFFE00,32'h7FFFFFFF,"SLL 7FFFFFFF by 9");
        vector(87,32'h00085243,1'b1,2'd2,5'd10,32'h003FFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 9");
        vector(88,32'h00084A80,1'b1,2'd1,5'd9,32'hFFFFFC00,32'h7FFFFFFF,"SLL 7FFFFFFF by 10");
        vector(89,32'h00085283,1'b1,2'd2,5'd10,32'h001FFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 10");
        vector(90,32'h00084AC0,1'b1,2'd1,5'd9,32'hFFFFF800,32'h7FFFFFFF,"SLL 7FFFFFFF by 11");
        vector(91,32'h000852C3,1'b1,2'd2,5'd10,32'h000FFFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 11");
        vector(92,32'h00084B00,1'b1,2'd1,5'd9,32'hFFFFF000,32'h7FFFFFFF,"SLL 7FFFFFFF by 12");
        vector(93,32'h00085303,1'b1,2'd2,5'd10,32'h0007FFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 12");
        vector(94,32'h00084B40,1'b1,2'd1,5'd9,32'hFFFFE000,32'h7FFFFFFF,"SLL 7FFFFFFF by 13");
        vector(95,32'h00085343,1'b1,2'd2,5'd10,32'h0003FFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 13");
        vector(96,32'h00084B80,1'b1,2'd1,5'd9,32'hFFFFC000,32'h7FFFFFFF,"SLL 7FFFFFFF by 14");
        vector(97,32'h00085383,1'b1,2'd2,5'd10,32'h0001FFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 14");
        vector(98,32'h00084BC0,1'b1,2'd1,5'd9,32'hFFFF8000,32'h7FFFFFFF,"SLL 7FFFFFFF by 15");
        vector(99,32'h000853C3,1'b1,2'd2,5'd10,32'h0000FFFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 15");
        vector(100,32'h00084C00,1'b1,2'd1,5'd9,32'hFFFF0000,32'h7FFFFFFF,"SLL 7FFFFFFF by 16");
        vector(101,32'h00085403,1'b1,2'd2,5'd10,32'h00007FFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 16");
        vector(102,32'h00084C40,1'b1,2'd1,5'd9,32'hFFFE0000,32'h7FFFFFFF,"SLL 7FFFFFFF by 17");
        vector(103,32'h00085443,1'b1,2'd2,5'd10,32'h00003FFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 17");
        vector(104,32'h00084C80,1'b1,2'd1,5'd9,32'hFFFC0000,32'h7FFFFFFF,"SLL 7FFFFFFF by 18");
        vector(105,32'h00085483,1'b1,2'd2,5'd10,32'h00001FFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 18");
        vector(106,32'h00084CC0,1'b1,2'd1,5'd9,32'hFFF80000,32'h7FFFFFFF,"SLL 7FFFFFFF by 19");
        vector(107,32'h000854C3,1'b1,2'd2,5'd10,32'h00000FFF,32'h7FFFFFFF,"SRA 7FFFFFFF by 19");
        vector(108,32'h00084D00,1'b1,2'd1,5'd9,32'hFFF00000,32'h7FFFFFFF,"SLL 7FFFFFFF by 20");
        vector(109,32'h00085503,1'b1,2'd2,5'd10,32'h000007FF,32'h7FFFFFFF,"SRA 7FFFFFFF by 20");
        vector(110,32'h00084D40,1'b1,2'd1,5'd9,32'hFFE00000,32'h7FFFFFFF,"SLL 7FFFFFFF by 21");
        vector(111,32'h00085543,1'b1,2'd2,5'd10,32'h000003FF,32'h7FFFFFFF,"SRA 7FFFFFFF by 21");
        vector(112,32'h00084D80,1'b1,2'd1,5'd9,32'hFFC00000,32'h7FFFFFFF,"SLL 7FFFFFFF by 22");
        vector(113,32'h00085583,1'b1,2'd2,5'd10,32'h000001FF,32'h7FFFFFFF,"SRA 7FFFFFFF by 22");
        vector(114,32'h00084DC0,1'b1,2'd1,5'd9,32'hFF800000,32'h7FFFFFFF,"SLL 7FFFFFFF by 23");
        vector(115,32'h000855C3,1'b1,2'd2,5'd10,32'h000000FF,32'h7FFFFFFF,"SRA 7FFFFFFF by 23");
        vector(116,32'h00084E00,1'b1,2'd1,5'd9,32'hFF000000,32'h7FFFFFFF,"SLL 7FFFFFFF by 24");
        vector(117,32'h00085603,1'b1,2'd2,5'd10,32'h0000007F,32'h7FFFFFFF,"SRA 7FFFFFFF by 24");
        vector(118,32'h00084E40,1'b1,2'd1,5'd9,32'hFE000000,32'h7FFFFFFF,"SLL 7FFFFFFF by 25");
        vector(119,32'h00085643,1'b1,2'd2,5'd10,32'h0000003F,32'h7FFFFFFF,"SRA 7FFFFFFF by 25");
        vector(120,32'h00084E80,1'b1,2'd1,5'd9,32'hFC000000,32'h7FFFFFFF,"SLL 7FFFFFFF by 26");
        vector(121,32'h00085683,1'b1,2'd2,5'd10,32'h0000001F,32'h7FFFFFFF,"SRA 7FFFFFFF by 26");
        vector(122,32'h00084EC0,1'b1,2'd1,5'd9,32'hF8000000,32'h7FFFFFFF,"SLL 7FFFFFFF by 27");
        vector(123,32'h000856C3,1'b1,2'd2,5'd10,32'h0000000F,32'h7FFFFFFF,"SRA 7FFFFFFF by 27");
        vector(124,32'h00084F00,1'b1,2'd1,5'd9,32'hF0000000,32'h7FFFFFFF,"SLL 7FFFFFFF by 28");
        vector(125,32'h00085703,1'b1,2'd2,5'd10,32'h00000007,32'h7FFFFFFF,"SRA 7FFFFFFF by 28");
        vector(126,32'h00084F40,1'b1,2'd1,5'd9,32'hE0000000,32'h7FFFFFFF,"SLL 7FFFFFFF by 29");
        vector(127,32'h00085743,1'b1,2'd2,5'd10,32'h00000003,32'h7FFFFFFF,"SRA 7FFFFFFF by 29");
        vector(128,32'h00084F80,1'b1,2'd1,5'd9,32'hC0000000,32'h7FFFFFFF,"SLL 7FFFFFFF by 30");
        vector(129,32'h00085783,1'b1,2'd2,5'd10,32'h00000001,32'h7FFFFFFF,"SRA 7FFFFFFF by 30");
        vector(130,32'h00084FC0,1'b1,2'd1,5'd9,32'h80000000,32'h7FFFFFFF,"SLL 7FFFFFFF by 31");
        vector(131,32'h000857C3,1'b1,2'd2,5'd10,32'h00000000,32'h7FFFFFFF,"SRA 7FFFFFFF by 31");
        vector(132,32'h3C08FFFF,1'b1,2'd0,5'd8,32'hFFFF0000,32'h00000000,"Pattern FFFFFFFF upper");
        vector(133,32'h3508FFFF,1'b1,2'd0,5'd8,32'hFFFFFFFF,32'h00000000,"Pattern FFFFFFFF lower");
        vector(134,32'h00084800,1'b1,2'd1,5'd9,32'hFFFFFFFF,32'hFFFFFFFF,"SLL FFFFFFFF by 0");
        vector(135,32'h00085003,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 0");
        vector(136,32'h00084840,1'b1,2'd1,5'd9,32'hFFFFFFFE,32'hFFFFFFFF,"SLL FFFFFFFF by 1");
        vector(137,32'h00085043,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 1");
        vector(138,32'h00084880,1'b1,2'd1,5'd9,32'hFFFFFFFC,32'hFFFFFFFF,"SLL FFFFFFFF by 2");
        vector(139,32'h00085083,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 2");
        vector(140,32'h000848C0,1'b1,2'd1,5'd9,32'hFFFFFFF8,32'hFFFFFFFF,"SLL FFFFFFFF by 3");
        vector(141,32'h000850C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 3");
        vector(142,32'h00084900,1'b1,2'd1,5'd9,32'hFFFFFFF0,32'hFFFFFFFF,"SLL FFFFFFFF by 4");
        vector(143,32'h00085103,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 4");
        vector(144,32'h00084940,1'b1,2'd1,5'd9,32'hFFFFFFE0,32'hFFFFFFFF,"SLL FFFFFFFF by 5");
        vector(145,32'h00085143,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 5");
        vector(146,32'h00084980,1'b1,2'd1,5'd9,32'hFFFFFFC0,32'hFFFFFFFF,"SLL FFFFFFFF by 6");
        vector(147,32'h00085183,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 6");
        vector(148,32'h000849C0,1'b1,2'd1,5'd9,32'hFFFFFF80,32'hFFFFFFFF,"SLL FFFFFFFF by 7");
        vector(149,32'h000851C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 7");
        vector(150,32'h00084A00,1'b1,2'd1,5'd9,32'hFFFFFF00,32'hFFFFFFFF,"SLL FFFFFFFF by 8");
        vector(151,32'h00085203,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 8");
        vector(152,32'h00084A40,1'b1,2'd1,5'd9,32'hFFFFFE00,32'hFFFFFFFF,"SLL FFFFFFFF by 9");
        vector(153,32'h00085243,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 9");
        vector(154,32'h00084A80,1'b1,2'd1,5'd9,32'hFFFFFC00,32'hFFFFFFFF,"SLL FFFFFFFF by 10");
        vector(155,32'h00085283,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 10");
        vector(156,32'h00084AC0,1'b1,2'd1,5'd9,32'hFFFFF800,32'hFFFFFFFF,"SLL FFFFFFFF by 11");
        vector(157,32'h000852C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 11");
        vector(158,32'h00084B00,1'b1,2'd1,5'd9,32'hFFFFF000,32'hFFFFFFFF,"SLL FFFFFFFF by 12");
        vector(159,32'h00085303,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 12");
        vector(160,32'h00084B40,1'b1,2'd1,5'd9,32'hFFFFE000,32'hFFFFFFFF,"SLL FFFFFFFF by 13");
        vector(161,32'h00085343,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 13");
        vector(162,32'h00084B80,1'b1,2'd1,5'd9,32'hFFFFC000,32'hFFFFFFFF,"SLL FFFFFFFF by 14");
        vector(163,32'h00085383,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 14");
        vector(164,32'h00084BC0,1'b1,2'd1,5'd9,32'hFFFF8000,32'hFFFFFFFF,"SLL FFFFFFFF by 15");
        vector(165,32'h000853C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 15");
        vector(166,32'h00084C00,1'b1,2'd1,5'd9,32'hFFFF0000,32'hFFFFFFFF,"SLL FFFFFFFF by 16");
        vector(167,32'h00085403,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 16");
        vector(168,32'h00084C40,1'b1,2'd1,5'd9,32'hFFFE0000,32'hFFFFFFFF,"SLL FFFFFFFF by 17");
        vector(169,32'h00085443,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 17");
        vector(170,32'h00084C80,1'b1,2'd1,5'd9,32'hFFFC0000,32'hFFFFFFFF,"SLL FFFFFFFF by 18");
        vector(171,32'h00085483,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 18");
        vector(172,32'h00084CC0,1'b1,2'd1,5'd9,32'hFFF80000,32'hFFFFFFFF,"SLL FFFFFFFF by 19");
        vector(173,32'h000854C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 19");
        vector(174,32'h00084D00,1'b1,2'd1,5'd9,32'hFFF00000,32'hFFFFFFFF,"SLL FFFFFFFF by 20");
        vector(175,32'h00085503,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 20");
        vector(176,32'h00084D40,1'b1,2'd1,5'd9,32'hFFE00000,32'hFFFFFFFF,"SLL FFFFFFFF by 21");
        vector(177,32'h00085543,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 21");
        vector(178,32'h00084D80,1'b1,2'd1,5'd9,32'hFFC00000,32'hFFFFFFFF,"SLL FFFFFFFF by 22");
        vector(179,32'h00085583,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 22");
        vector(180,32'h00084DC0,1'b1,2'd1,5'd9,32'hFF800000,32'hFFFFFFFF,"SLL FFFFFFFF by 23");
        vector(181,32'h000855C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 23");
        vector(182,32'h00084E00,1'b1,2'd1,5'd9,32'hFF000000,32'hFFFFFFFF,"SLL FFFFFFFF by 24");
        vector(183,32'h00085603,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 24");
        vector(184,32'h00084E40,1'b1,2'd1,5'd9,32'hFE000000,32'hFFFFFFFF,"SLL FFFFFFFF by 25");
        vector(185,32'h00085643,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 25");
        vector(186,32'h00084E80,1'b1,2'd1,5'd9,32'hFC000000,32'hFFFFFFFF,"SLL FFFFFFFF by 26");
        vector(187,32'h00085683,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 26");
        vector(188,32'h00084EC0,1'b1,2'd1,5'd9,32'hF8000000,32'hFFFFFFFF,"SLL FFFFFFFF by 27");
        vector(189,32'h000856C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 27");
        vector(190,32'h00084F00,1'b1,2'd1,5'd9,32'hF0000000,32'hFFFFFFFF,"SLL FFFFFFFF by 28");
        vector(191,32'h00085703,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 28");
        vector(192,32'h00084F40,1'b1,2'd1,5'd9,32'hE0000000,32'hFFFFFFFF,"SLL FFFFFFFF by 29");
        vector(193,32'h00085743,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 29");
        vector(194,32'h00084F80,1'b1,2'd1,5'd9,32'hC0000000,32'hFFFFFFFF,"SLL FFFFFFFF by 30");
        vector(195,32'h00085783,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 30");
        vector(196,32'h00084FC0,1'b1,2'd1,5'd9,32'h80000000,32'hFFFFFFFF,"SLL FFFFFFFF by 31");
        vector(197,32'h000857C3,1'b1,2'd2,5'd10,32'hFFFFFFFF,32'hFFFFFFFF,"SRA FFFFFFFF by 31");
        vector(198,32'h3C080000,1'b1,2'd0,5'd8,32'h00000000,32'h00000000,"Pattern 00000000 upper");
        vector(199,32'h35080000,1'b1,2'd0,5'd8,32'h00000000,32'h00000000,"Pattern 00000000 lower");
        vector(200,32'h00084800,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 0");
        vector(201,32'h00085003,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 0");
        vector(202,32'h00084840,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 1");
        vector(203,32'h00085043,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 1");
        vector(204,32'h00084880,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 2");
        vector(205,32'h00085083,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 2");
        vector(206,32'h000848C0,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 3");
        vector(207,32'h000850C3,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 3");
        vector(208,32'h00084900,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 4");
        vector(209,32'h00085103,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 4");
        vector(210,32'h00084940,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 5");
        vector(211,32'h00085143,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 5");
        vector(212,32'h00084980,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 6");
        vector(213,32'h00085183,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 6");
        vector(214,32'h000849C0,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 7");
        vector(215,32'h000851C3,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 7");
        vector(216,32'h00084A00,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 8");
        vector(217,32'h00085203,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 8");
        vector(218,32'h00084A40,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 9");
        vector(219,32'h00085243,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 9");
        vector(220,32'h00084A80,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 10");
        vector(221,32'h00085283,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 10");
        vector(222,32'h00084AC0,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 11");
        vector(223,32'h000852C3,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 11");
        vector(224,32'h00084B00,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 12");
        vector(225,32'h00085303,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 12");
        vector(226,32'h00084B40,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 13");
        vector(227,32'h00085343,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 13");
        vector(228,32'h00084B80,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 14");
        vector(229,32'h00085383,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 14");
        vector(230,32'h00084BC0,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 15");
        vector(231,32'h000853C3,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 15");
        vector(232,32'h00084C00,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 16");
        vector(233,32'h00085403,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 16");
        vector(234,32'h00084C40,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 17");
        vector(235,32'h00085443,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 17");
        vector(236,32'h00084C80,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 18");
        vector(237,32'h00085483,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 18");
        vector(238,32'h00084CC0,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 19");
        vector(239,32'h000854C3,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 19");
        vector(240,32'h00084D00,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 20");
        vector(241,32'h00085503,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 20");
        vector(242,32'h00084D40,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 21");
        vector(243,32'h00085543,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 21");
        vector(244,32'h00084D80,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 22");
        vector(245,32'h00085583,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 22");
        vector(246,32'h00084DC0,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 23");
        vector(247,32'h000855C3,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 23");
        vector(248,32'h00084E00,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 24");
        vector(249,32'h00085603,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 24");
        vector(250,32'h00084E40,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 25");
        vector(251,32'h00085643,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 25");
        vector(252,32'h00084E80,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 26");
        vector(253,32'h00085683,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 26");
        vector(254,32'h00084EC0,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 27");
        vector(255,32'h000856C3,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 27");
        vector(256,32'h00084F00,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 28");
        vector(257,32'h00085703,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 28");
        vector(258,32'h00084F40,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 29");
        vector(259,32'h00085743,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 29");
        vector(260,32'h00084F80,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 30");
        vector(261,32'h00085783,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 30");
        vector(262,32'h00084FC0,1'b1,2'd1,5'd9,32'h00000000,32'h00000000,"SLL 00000000 by 31");
        vector(263,32'h000857C3,1'b1,2'd2,5'd10,32'h00000000,32'h00000000,"SRA 00000000 by 31");
        vector(264,32'h34080080,1'b1,2'd0,5'd8,32'h00000080,32'h00000000,"Fibonacci-style byte setup");
        vector(265,32'h00084600,1'b1,2'd1,5'd8,32'h80000000,32'h00000080,"Fibonacci-style SLL in place");
        vector(266,32'h00084603,1'b1,2'd2,5'd8,32'hFFFFFF80,32'h80000000,"Fibonacci-style SRA in place");
        vector(267,32'h25090001,1'b1,2'd0,5'd9,32'hFFFFFF81,32'h00000000,"Dependent ADDIU after SRA");
        vector(268,32'h00080040,1'b1,2'd1,5'd0,32'hFFFFFF00,32'hFFFFFF80,"SLL targets zero");
        vector(269,32'h000807C3,1'b1,2'd2,5'd0,32'hFFFFFFFF,32'hFFFFFF80,"SRA targets zero");
        vector(270,32'h200A0001,1'b1,2'd0,5'd10,32'h00000001,32'h00000000,"Read architectural zero");
        vector(271,32'h00000000,1'b0,2'd0,5'd9,32'hFFFFFF81,32'h00000000,"Canonical NOP");
        vector(272,32'h00284840,1'b0,2'd0,5'd9,32'hFFFFFF81,32'h00000000,"Invalid SLL rs leaves guard intact");
        vector(273,32'h00284843,1'b0,2'd0,5'd9,32'hFFFFFF81,32'h00000000,"Invalid SRA rs leaves guard intact");
        #199; reset=0; @(posedge clock); #1;
        for (i=0;i<N;i=i+1) begin
            ok=(dut.pc_current === (32'h00400000+4*i)) &&
               (dut.instruction === program_words[i]) &&
               (dut.pc_next === (32'h00400000+4*(i+1))) &&
               (dut.reg_write === expected_rw[i]) &&
               (dut.shift_writeback === (expected_mode[i]!=0)) &&
               (dut.shift_right_arith === (expected_mode[i]==2)) &&
               (dut.branch_taken === 1'b0) && (dut.jump_taken === 1'b0) &&
               (dut.mem_read === 1'b0) && (dut.mem_write === 1'b0) &&
               (dut.mem_to_reg === 1'b0) && (dut.link_writeback === 1'b0) &&
               (dut.link_to_ra === 1'b0) &&
               (serial_rden === 1'b0) && (serial_wren === 1'b0);
            if (expected_mode[i]!=0) begin
                ok=ok && (dut.reg_dst===1'b1) && (dut.alu_src===1'b0) &&
                    (dut.imm_zero_ext===1'b0) && (dut.lui_writeback===1'b0) &&
                    (dut.read_data2===expected_src[i]) &&
                    (dut.shamt===program_words[i][10:6]) &&
                    (dut.shift_data===expected_wb[i]);
            end
            if (expected_rw[i])
                ok=ok && (dut.write_addr===expected_dest[i]) && (dut.write_data===expected_wb[i]);
            $display("%0s PC=%08h INST=%08h shift=%b arith=%b wb=%08h expected=%08h",
                descriptions[i],dut.pc_current,dut.instruction,dut.shift_writeback,
                dut.shift_right_arith,dut.write_data,expected_wb[i]);
            @(posedge clock); #1;
            ok=ok && (dut.pc_current === (32'h00400000+4*(i+1))) &&
                (dut.instruction===program_words[i+1]);
            if (expected_dest[i]!=0)
                ok=ok && (dut.regfile.registers[expected_dest[i]]===expected_wb[i]);
            // Register zero is hardwired on read; the following ADDI verifies it.
            if (ok===1'b1) begin passed=passed+1; $display("PASS: %0s",descriptions[i]); end
            else begin failed=failed+1; $display("FAIL: %0s",descriptions[i]); end
        end
        if (dut.regfile.registers[8]!==32'hFFFFFF80 ||
            dut.regfile.registers[9]!==32'hFFFFFF81 ||
            dut.regfile.registers[10]!==32'h00000001) $fatal(1,"Shift final state incorrect");
        $display("Total Tests : %0d",passed+failed);
        $display("Passed      : %0d",passed);
        $display("Failed      : %0d",failed);
        if (failed!=0 || passed!=N) $fatal(1,"SHIFT CHECKS FAILED");
        $display("ALL 274 SHIFT CHECKS PASSED"); $finish;
    end
    initial begin #10000; $fatal(1,"Shift test timeout"); end
endmodule
