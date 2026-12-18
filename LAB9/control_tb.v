`timescale 1ns/1ps
module control_tb;
    reg [31:0] instruction;
    reg [31:0] operand_a, operand_b;
    wire reg_dst, reg_write, alu_src, mem_read, mem_write, mem_to_reg;
    wire imm_zero_ext, lui_writeback, load_unsigned, link_writeback, link_to_ra;
    wire shift_writeback, shift_right_arith;
    wire [1:0] mem_size;
    wire [5:0] alu_func;
    wire [31:0] signed_imm, unsigned_imm, extended_imm, alu_b, alu_result;
    wire branch, jump;
    integer passed=0, failed=0;
    control dut (.instruction(instruction), .reg_dst(reg_dst), .reg_write(reg_write),
        .alu_src(alu_src), .alu_func(alu_func), .mem_read(mem_read), .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .imm_zero_ext(imm_zero_ext), .lui_writeback(lui_writeback),
        .mem_size(mem_size), .load_unsigned(load_unsigned), .link_writeback(link_writeback),
        .link_to_ra(link_to_ra), .shift_writeback(shift_writeback),
        .shift_right_arith(shift_right_arith));
    sign_extender sign_ext (.immediate(instruction[15:0]), .extended(signed_imm));
    zero_extender zero_ext (.immediate(instruction[15:0]), .extended(unsigned_imm));
    mux2 #(.WIDTH(32)) ext_mux (.a(signed_imm), .b(unsigned_imm), .select(imm_zero_ext), .y(extended_imm));
    mux2 #(.WIDTH(32)) src_mux (.a(operand_b), .b(extended_imm), .select(alu_src), .y(alu_b));
    alu alu_dut (.Func_in(alu_func), .A_in(operand_a), .B_in(alu_b),
        .O_out(alu_result), .Branch_out(branch), .Jump_out(jump));
    // Packed order: dst,write,src,func,read,store,mem_to_reg,zero,lui,size,unsigned,link,ra,shift,arith.
    wire [20:0] actual = {reg_dst,reg_write,alu_src,alu_func,mem_read,mem_write,
        mem_to_reg,imm_zero_ext,lui_writeback,mem_size,load_unsigned,link_writeback,link_to_ra,shift_writeback,shift_right_arith};
    task result(input reg ok, input string name);
        begin
            if (ok === 1'b1) begin passed=passed+1; $display("PASS: %s",name); end
            else begin failed=failed+1; $display("FAIL: %s",name); end
        end
    endtask
    task check(input [31:0] inst,input [20:0] expected,input string name);
        begin
            instruction=inst; operand_a=32'h5; operand_b=32'h3; #10;
            $display("%s INST=%08h ctrl=%021b expected=%021b",name,inst,actual,expected);
            result(actual===expected,name);
        end
    endtask
    task arithmetic(input [31:0] inst,input [31:0] a,input [31:0] b,
        input [31:0] expected,input [20:0] expected_ctrl,input string name);
        begin
            instruction=inst; operand_a=a; operand_b=b; #10;
            $display("%s INST=%08h A=%08h B=%08h result=%08h expected=%08h",name,inst,a,alu_b,alu_result,expected);
            result((actual===expected_ctrl)&&(alu_result===expected)&&(branch===1'b0)&&(jump===1'b0),name);
        end
    endtask
    initial begin
        $dumpfile("control_final_tb.vcd"); $dumpvars(0,control_tb);
        check(32'h012A4020,21'b110100000000001100000,"ADD");
        check(32'h012A4021,21'b110100001000001100000,"ADDU");
        check(32'h012A4022,21'b110100010000001100000,"SUB");
        check(32'h012A4023,21'b110100011000001100000,"SUBU");
        check(32'h012A4024,21'b110100100000001100000,"AND");
        check(32'h012A4025,21'b110100101000001100000,"OR");
        check(32'h012A4026,21'b110100110000001100000,"XOR");
        check(32'h012A4027,21'b110100111000001100000,"NOR");
        check(32'h012A402A,21'b110101010000001100000,"SLT");
        check(32'h012A402B,21'b110101011000001100000,"SLTU");
        check(32'h21288001,21'b011100000000001100000,"ADDI");
        check(32'h25288001,21'b011100001000001100000,"ADDIU");
        check(32'h31288001,21'b011100100000101100000,"ANDI");
        check(32'h35288001,21'b011100101000101100000,"ORI");
        check(32'h39288001,21'b011100110000101100000,"XORI");
        check(32'h3C08ABCD,21'b011100000000011100000,"LUI");
        check(32'h8128FFFC,21'b011100000101000000000,"LB");
        check(32'h8528FFFC,21'b011100000101000100000,"LH");
        check(32'h8D28FFFC,21'b011100000101001100000,"LW");
        check(32'h9128FFFC,21'b011100000101000010000,"LBU");
        check(32'h9528FFFC,21'b011100000101000110000,"LHU");
        check(32'hA128FFFC,21'b001100000010000000000,"SB");
        check(32'hA528FFFC,21'b001100000010000100000,"SH");
        check(32'hAD28FFFC,21'b001100000010001100000,"SW");
        check(32'h112AFFFE,21'b000111100000001100000,"BEQ");
        check(32'h152AFFFE,21'b000111101000001100000,"BNE");
        check(32'h0520FFFE,21'b000111000000001100000,"BLTZ");
        check(32'h0521FFFE,21'b000111001000001100000,"BGEZ");
        check(32'h1920FFFE,21'b000111110000001100000,"BLEZ");
        check(32'h1D20FFFE,21'b000111111000001100000,"BGTZ");
        check(32'h08100004,21'b000111010000001100000,"J");
        check(32'h01200008,21'b000111011000001100000,"JR");
        check(32'h0C100004,21'b010111010000001101100,"JAL");
        check(32'h01204009,21'b110111011000001101000,"JALR");
        check(32'h00000000,21'b000100000000001100000,"NOP");
        check(32'h05220002,21'b000100000000001100000,"Unsupported REGIMM");
        check(32'h19210002,21'b000100000000001100000,"Invalid BLEZ rt");
        check(32'h1D210002,21'b000100000000001100000,"Invalid BGTZ rt");
        check(32'h01204008,21'b000100000000001100000,"Invalid JR rd");
        check(32'h01214009,21'b000100000000001100000,"Invalid JALR rt");
        check(32'hFD280001,21'b000100000000001100000,"Unsupported opcode");
        check(32'h8D28FFFC,21'b011100000101001100000,"LW repeat");
        check(32'hAD28FFFC,21'b001100000010001100000,"SW repeat");
        check(32'h012A4020,21'b110100000000001100000,"ADD repeat");
        arithmetic(32'h012A4021,32'h00000005,32'h00000003,32'h00000008,21'b110100001000001100000,"ADDU normal");
        arithmetic(32'h012A4021,32'hFFFFFFFF,32'h00000001,32'h00000000,21'b110100001000001100000,"ADDU wraparound");
        arithmetic(32'h012A4021,32'h7FFFFFFF,32'h00000001,32'h80000000,21'b110100001000001100000,"ADDU signed boundary");
        arithmetic(32'h012A4023,32'h0000000A,32'h00000003,32'h00000007,21'b110100011000001100000,"SUBU normal");
        arithmetic(32'h012A4023,32'h00000000,32'h00000001,32'hFFFFFFFF,21'b110100011000001100000,"SUBU wraparound");
        arithmetic(32'h25280005,32'h0000000A,32'h00000000,32'h0000000F,21'b011100001000001100000,"ADDIU positive immediate");
        arithmetic(32'h2528FFFF,32'h0000000A,32'h00000000,32'h00000009,21'b011100001000001100000,"ADDIU negative immediate");
        arithmetic(32'h25288000,32'h00000000,32'h00000000,32'hFFFF8000,21'b011100001000001100000,"ADDIU sign extension boundary");
        check(32'h00084E00,21'b110100000000001100010,"SLL");
        check(32'h00084E03,21'b110100000000001100011,"SRA");
        check(32'h00080040,21'b110100000000001100010,"SLL zero destination");
        check(32'h000807C3,21'b110100000000001100011,"SRA zero destination");
        check(32'h00284840,21'b000100000000001100000,"Invalid SLL rs");
        check(32'h00284843,21'b000100000000001100000,"Invalid SRA rs");
        $display("Total Tests : %0d",passed+failed);
        $display("Passed      : %0d",passed);
        $display("Failed      : %0d",failed);
        if (failed!=0 || passed!=58) $fatal(1,"FINAL CONTROL CHECKS FAILED");
        $display("ALL 58 FINAL CONTROL CHECKS PASSED"); $finish;
    end
endmodule
