`timescale 1 ns/1 ps

module blink_tb;

    reg clk = 0;
    wire led_0, led_1, led_2;

    blink dut (
        .clk  (clk),
        .led_0(led_0),
        .led_1(led_1),
        .led_2(led_2)
    );

    initial begin
        $dumpfile("blink_tb.vcd");
        $dumpvars(0, blink_tb);

        $display("\nStarting simulation...\n");
        $display("  Time | 0 1 2");
        $display("-------+------");

        // Use the monitor task to automaticaly display any change
        $monitor("%6d | %b %b %b", $time, led_0, led_1, led_2);

        forever #5 clk = !clk;
    end

    initial begin
        #100000;

        $display("\nSimulation finished\n");
        $finish;
    end

endmodule
