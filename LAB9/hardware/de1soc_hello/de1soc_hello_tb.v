`timescale 1ns/1ps
module de1soc_hello_tb;
    reg clock = 0;
    always #10 clock = ~clock;
    reg key_n = 0;
    wire [9:0] led;
    de1soc_hello dut (.CLOCK_50(clock), .KEY0_N(key_n), .LEDR(led));
    reg test_reset = 1, send = 0;
    reg [7:0] data = 0;
    wire [7:0] last;
    wire ok, fail;
    hello_output_checker unit_test (.clock(clock), .reset(test_reset), .serial_wren(send),
        .serial_byte(data), .last_byte(last), .passed(ok), .failed(fail));
    reg [95:0] expected = 96'h48656c6c6f20576f726c640a;
    integer i;
    integer observed = 0;
    integer checks = 0;
    task check;
        input condition;
        input [511:0] label;
        begin
            if (condition !== 1'b1) $fatal(1,"FAIL: %0s",label);
            checks = checks + 1;
            $display("PASS: %0s",label);
        end
    endtask
    task clear_checker;
        begin
            @(negedge clock); test_reset = 1; send = 0;
            repeat (3) @(negedge clock);
            test_reset = 0;
        end
    endtask
    task send_byte;
        input [7:0] value;
        begin
            @(negedge clock); data = value; send = 1;
            @(negedge clock); send = 0;
        end
    endtask
    // Observe the real processor's registered MMIO byte at the same sampling edge as the checker.
    always @(posedge clock) begin
        if (dut.reset) observed = 0;
        else if (dut.serial_wren === 1'b1) begin
            if (observed >= 12 || dut.serial_byte !== expected[95-8*observed -: 8])
                $fatal(1,"Integrated serial mismatch at index %0d: %h", observed, dut.serial_byte);
            observed = observed + 1;
        end else if (dut.serial_wren !== 1'b0) begin
            $fatal(1,"Unknown integrated serial strobe");
        end
    end
    initial begin
        $dumpfile("de1soc_hello.vcd");
        $dumpvars(1,de1soc_hello_tb);
        $dumpvars(1,dut);
        $dumpvars(1,dut.checker_inst);
        repeat (10) @(negedge clock);
        check(led === 10'h000,"Board reset clears LEDs");
        key_n = 1;
        repeat (1100) @(negedge clock);
        check(observed == 12,"Integrated processor emitted all 12 bytes");
        check(led === 10'h10a,"Integrated board PASS and final newline 0A");
        repeat (50) @(negedge clock);
        check(led === 10'h10a,"Integrated board retains PASS in idle loop");
        key_n = 0;
        repeat (10) @(negedge clock);
        check(led === 10'h000,"Button reset clears previous result");
        key_n = 1;
        repeat (1100) @(negedge clock);
        check(observed == 12 && led === 10'h10a,"Integrated processor repeats after reset");
        // Independently inject correct and incorrect data into the checker.
        clear_checker;
        for (i=0;i<12;i=i+1) send_byte(expected[95-8*i -: 8]);
        check(!ok && !fail,"Checker waits for observation deadline");
        repeat (1024) @(negedge clock);
        check(ok && !fail && last==8'h0a,"Correct output passes");
        send_byte(8'h21);
        check(!ok && fail,"Extra byte after PASS causes FAIL");
        clear_checker;
        send_byte(8'h00);
        check(!ok && fail,"Wrong first byte causes FAIL");
        clear_checker;
        repeat (1025) @(negedge clock);
        check(!ok && fail,"Missing output times out");
        clear_checker;
        for (i=0;i<11;i=i+1) send_byte(expected[95-8*i -: 8]);
        repeat (1024) @(negedge clock);
        check(!ok && fail,"Truncated sequence times out");
        $display("BOARD WRAPPER TEST PASSED: %0d / 12 checks", checks);
        $finish;
    end
    initial begin
        #200000;
        $fatal(1,"Testbench timeout");
    end
endmodule
