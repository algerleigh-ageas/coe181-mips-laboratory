`timescale 1ns/1ps
module de1soc_hello_uart_tb;
    reg clock=0;
    always #10 clock=~clock;
    reg key_n=0;
    wire [9:0] led;
    de1soc_hello_uart dut(.CLOCK_50(clock),.KEY0_N(key_n),.LEDR(led));
    reg [95:0] expected=96'h48656c6c6f20576f726c640a;
    integer checks=0, i;
    task check;
        input condition;
        input [511:0] label;
        begin
            if (condition !== 1'b1) $fatal(1,"FAIL: %0s",label);
            checks=checks+1; $display("PASS: %0s",label);
        end
    endtask
    task check_bytes;
        begin
            for(i=0;i<12;i=i+1)
                if(dut.uart_ip.bytes[i] !== expected[95-8*i -: 8])
                    $fatal(1,"Wrong UART byte %0d",i);
        end
    endtask
    initial begin
        $dumpfile("uart_wrapper.vcd");
        $dumpvars(1,de1soc_hello_uart_tb);
        $dumpvars(1,dut);
        $dumpvars(1,dut.tx);
        repeat(10) @(negedge clock);
        check(led===10'h000,"Reset clears LED result");
        key_n=1;
        repeat(1200) @(negedge clock);
        check(led===10'h10a,"Actual CPU output passes original checker");
        check(dut.queued==12 && dut.uart_ip.received==0 && !dut.overflow,"All 12 bytes buffered while WSPACE is zero");
        repeat(600) @(negedge clock);
        check(dut.uart_ip.received==12 && dut.queued==0,"All 12 UART writes accepted exactly once");
        check_bytes;
        check(1'b1,"UART bytes match exact Hello World sequence");
        check(dut.uart_ip.read_stalls>0 && dut.uart_ip.write_stalls>0 && dut.uart_ip.zero_reads>0,"Read stalls, write stalls and zero space exercised");
        repeat(100) @(negedge clock);
        check(dut.uart_ip.received==12 && led===10'h10a,"No extra writes during idle");
        key_n=0;
        repeat(10) @(negedge clock);
        check(dut.queued==0 && dut.uart_ip.received==0 && led===0,"Button resets queue, sink and LEDs");
        key_n=1;
        repeat(1800) @(negedge clock);
        check(dut.uart_ip.received==12 && dut.queued==0 && led===10'h10a,"Second execution drains completely");
        check_bytes;
        check(1'b1,"Second sequence exact");
        $display("UART WRAPPER TEST PASSED: %0d / 10 checks",checks);
        $finish;
    end
    initial begin #200000; $fatal(1,"Timeout"); end
endmodule
