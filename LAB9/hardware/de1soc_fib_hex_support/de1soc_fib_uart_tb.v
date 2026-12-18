`timescale 1ns/1ps
module de1soc_fib_uart_tb;
    reg clock=0;
    always #10 clock=~clock;
    reg key_n=0;
    wire [9:0] led;
    wire [6:0] h0,h1,h2,h3,h4,h5;
    de1soc_fib_uart #(.DISPLAY_CYCLES(2000)) dut(.CLOCK_50(clock),.KEY0_N(key_n),.LEDR(led),
        .HEX0(h0),.HEX1(h1),.HEX2(h2),.HEX3(h3),.HEX4(h4),.HEX5(h5));
    reg [13:0] expected_hex [0:9];
    integer j;
    time previous_sample;
    reg [215:0] expected=216'h530a300a310a310a320a330a350a380a31330a32310a33340a450a;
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
            for(i=0;i<27;i=i+1)
                if(dut.uart_ip.bytes[i] !== expected[215-8*i -: 8])
                    $fatal(1,"Wrong UART byte %0d",i);
        end
    endtask
    initial begin
        expected_hex[0]={7'h7f,7'h40}; expected_hex[1]={7'h7f,7'h79};
        expected_hex[2]={7'h7f,7'h79}; expected_hex[3]={7'h7f,7'h24};
        expected_hex[4]={7'h7f,7'h30}; expected_hex[5]={7'h7f,7'h12};
        expected_hex[6]={7'h7f,7'h00}; expected_hex[7]={7'h79,7'h30};
        expected_hex[8]={7'h24,7'h79}; expected_hex[9]={7'h30,7'h19};
        $dumpfile("fib_uart_wrapper.vcd");
        $dumpvars(1,de1soc_fib_uart_tb);
        $dumpvars(1,dut);
        $dumpvars(1,dut.tx);
        repeat(10) @(negedge clock);
        check(led===10'h000,"Reset clears LED result");
        check({h5,h4,h3,h2,h1,h0} === {6{7'h7f}},"HEX blank during reset");
        key_n=1;
        repeat(8500) @(negedge clock);
        check(led===10'h10a,"Actual CPU output passes Fibonacci checker");
        check(dut.queued==27 && dut.uart_ip.received==0 && !dut.overflow,"All 27 bytes buffered while WSPACE is zero");
        repeat(1000) @(negedge clock);
        check(dut.uart_ip.received==27 && dut.queued==0,"All 27 UART writes accepted exactly once");
        check_bytes;
        check(1'b1,"UART bytes match exact Fibonacci sequence");
        check(dut.uart_ip.read_stalls>0 && dut.uart_ip.write_stalls>0 && dut.uart_ip.zero_reads>0,"Read stalls, write stalls and zero space exercised");
        repeat(100) @(negedge clock);
        check(dut.uart_ip.received==27 && led===10'h10a,"No extra writes during idle");
        key_n=0;
        repeat(10) @(negedge clock);
        check(dut.queued==0 && dut.uart_ip.received==0 && led===0,"Button resets queue, sink and LEDs");
        key_n=1;
        repeat(9500) @(negedge clock);
        check(dut.uart_ip.received==27 && dut.queued==0 && led===10'h10a,"Second execution drains completely");
        check_bytes;
        check(1'b1,"Second sequence exact");
        check(dut.number_count==10 && dut.display_visible && !dut.display_error,"Ten actual decimal lines captured");
        for(j=0;j<10;j=j+1) begin
            wait(dut.display_visible && dut.display_index==j);
            @(negedge clock);
            if(j>=2 && ($time-previous_sample)!=40000) $fatal(1,"Incorrect display interval");
            previous_sample=$time;
            $display("HEX sequence index %0d: HEX1=%02h HEX0=%02h",j,h1,h0);
            check({h5,h4,h3,h2} === {4{7'h7f}} && {h1,h0} === expected_hex[j],
                  "Expected decimal number on active-low HEX pins");
        end
        repeat(4000) @(negedge clock);
        check(dut.display_index==9 && {h1,h0}===expected_hex[9],"Final number held");
        key_n=0; repeat(10) @(negedge clock);
        check(!dut.display_visible && dut.number_count==0 && {h5,h4,h3,h2,h1,h0} === {6{7'h7f}},"Reset clears captured sequence and display");
        $display("FIB HEX UART WRAPPER TEST PASSED: %0d / 24 checks",checks);
        $finish;
    end
    initial begin #1500000; $fatal(1,"Timeout"); end
endmodule
