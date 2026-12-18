`timescale 1ns/1ps
module application_benchmark_tb;
    reg clock = 0;
    reg reset = 1;
    wire [7:0] serial_out;
    wire serial_rden, serial_wren;
    processor dut (
        .clock(clock), .reset(reset), .serial_in(8'h00),
        .serial_valid_in(1'b0), .serial_ready_in(1'b1),
        .serial_out(serial_out), .serial_rden_out(serial_rden),
        .serial_wren_out(serial_wren)
    );
    always #10 clock = ~clock;
    integer mode, expected_cycles, max_words;
    reg [31:0] stop_pc, old_pc, old_inst, predicted_pc;
    integer cycles=0, nops=0, zero_adds=0, sll_count=0, sra_count=0;
    integer received=0, trace_file, serial_file, hex_file;
    integer expected_nops, expected_zero_adds, expected_sll, expected_sra;
    integer expected_len;
    reg [255:0] expected_output;
    reg [7:0] expected_byte;
    reg old_branch, old_jump;
    reg [31:0] old_write_data;
    reg [4:0] old_write_addr;
    reg old_reg_write, old_mem_write, old_mem_read;
    reg [31:0] old_addr;
    initial begin
        if (!$value$plusargs("mode=%d",mode)) $fatal(1,"Missing mode");
        if (!$value$plusargs("words=%d",max_words)) $fatal(1,"Missing ROM word limit");
        if (max_words<1 || max_words>1024) $fatal(1,"Bad ROM word limit");
        expected_zero_adds=0; expected_sll=0; expected_sra=0;
        case(mode)
            0: begin // no-branch Hello World
                stop_pc=32'h004000a0; expected_cycles=40; expected_nops=13;
                expected_output="Hello World"; expected_len=11;
            end
            1: begin // branched Hello World
                stop_pc=32'h00400020; expected_cycles=554; expected_nops=126;
                expected_output="Hello World\n"; expected_len=12;
            end
            2: begin // Fibonacci
                stop_pc=32'h00400020; expected_cycles=4159; expected_nops=900;
                expected_sll=30; expected_sra=30;
                expected_output="S\n0\n1\n1\n2\n3\n5\n8\n13\n21\n34\nE\n";
                expected_len=27;
            end
            3: begin // simplified test, last meaningful instruction 00400104
                stop_pc=32'h00400108; expected_cycles=89; expected_nops=7;
                expected_zero_adds=11;
                expected_output="Hello World"; expected_len=11;
            end
            default: $fatal(1,"Invalid benchmark mode");
        endcase
        trace_file=$fopen("execution_trace.csv","w");
        serial_file=$fopen("serial.txt","w");
        hex_file=$fopen("serial.hex","w");
        if (!trace_file || !serial_file || !hex_file) $fatal(1,"Could not open evidence files");
        $fdisplay(trace_file,"cycle,pc,instruction,next_pc,branch_taken,jump_taken,reg_write,write_addr,write_data,mem_read,mem_write,alu_result,serial_valid,serial_byte");
        $dumpfile("application_benchmark.vcd");
        $dumpvars(0,application_benchmark_tb);
        #200; reset=0;
        // Fetch first instruction. This edge is not an execution/retirement edge.
        @(posedge clock); #1;
        if (dut.pc_current !== 32'h00400000) $fatal(1,"Incorrect first PC %h",dut.pc_current);
        while (dut.pc_current !== stop_pc) begin
            @(posedge clock);
            old_pc=dut.pc_current; old_inst=dut.instruction;
            predicted_pc=dut.pc_next;
            old_branch=dut.branch_taken; old_jump=dut.jump_taken;
            old_reg_write=dut.reg_write; old_write_addr=dut.write_addr; old_write_data=dut.write_data;
            old_mem_read=dut.mem_read; old_mem_write=dut.mem_write; old_addr=dut.alu_result;
            if ((^old_pc)===1'bx || (^old_inst)===1'bx || (^predicted_pc)===1'bx)
                $fatal(1,"Unknown PC/instruction at cycle %0d: %h %h",cycles+1,old_pc,old_inst);
            if (old_pc<32'h00400000 || old_pc>=32'h00400000+4*max_words || old_pc[1:0]!=0)
                $fatal(1,"PC outside loaded program: %h",old_pc);
            cycles=cycles+1;
            if (cycles>10000) $fatal(1,"Execution timeout");
            if (old_inst==32'h00000000) nops=nops+1;
            if (old_inst==32'h00000020) zero_adds=zero_adds+1;
            if (old_inst!=0 && old_inst[31:26]==0 && old_inst[5:0]==0) sll_count=sll_count+1;
            if (old_inst[31:26]==0 && old_inst[5:0]==3) sra_count=sra_count+1;
            // Sample serial output after the MMIO register's nonblocking update.
            #1;
            if (dut.pc_current !== predicted_pc) $fatal(1,"PC update mismatch");
            if (serial_wren===1'b1) begin
                if (received>=expected_len) $fatal(1,"Extra serial byte %h",serial_out);
                expected_byte=expected_output >> (8*(expected_len-1-received));
                if (serial_out !== expected_byte) $fatal(1,"Serial byte %0d: got %h expected %h",received,serial_out,expected_byte);
                $fwrite(serial_file,"%c",serial_out);
                $fdisplay(hex_file,"%02h",serial_out);
                $display("SERIAL cycle=%0d pc=%08h byte=%02h",cycles,old_pc,serial_out);
                received=received+1;
            end else if (serial_wren!==1'b0) $fatal(1,"Unknown serial write enable");
            $fdisplay(trace_file,"%0d,%08h,%08h,%08h,%b,%b,%b,%0d,%08h,%b,%b,%08h,%b,%02h",
                cycles,old_pc,old_inst,dut.pc_current,old_branch,old_jump,old_reg_write,old_write_addr,old_write_data,
                old_mem_read,old_mem_write,old_addr,serial_wren,serial_out);
        end
        $fclose(trace_file); $fclose(serial_file); $fclose(hex_file);
        $display("Completion PC: %08h",dut.pc_current);
        $display("Cycles: %0d",cycles);
        $display("Executed instructions: %0d",cycles);
        $display("Executed canonical NOPs: %0d",nops);
        $display("Executed add zero,zero,zero: %0d",zero_adds);
        $display("Executed SLL: %0d",sll_count);
        $display("Executed SRA: %0d",sra_count);
        $display("Serial bytes: %0d",received);
        $display("Execution time ns: %0d",cycles*20);
        if (cycles!=expected_cycles || nops!=expected_nops || zero_adds!=expected_zero_adds ||
            sll_count!=expected_sll || sra_count!=expected_sra || received!=expected_len)
            $fatal(1,"Benchmark totals differ from independent reference");
        $display("APPLICATION BENCHMARK PASSED");
        $finish;
    end
endmodule
