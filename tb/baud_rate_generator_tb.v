`timescale 1ns / 1ps
module baud_rate_generator_tb;
    reg clk;
    reg resetn;
    wire tx_enb;
    wire rx_enb;
    baud_rate_generator dut(.clk(clk), .resetn(resetn), .tx_enb(tx_enb), .rx_enb(rx_enb));
    initial begin
        clk = 1'b0;
    end
    always #10 clk = ~clk;
    initial begin
        $dumpfile("baud_rate_waveforms.vcd");
        $dumpvars(0, baud_rate_generator_tb);
        resetn = 1'b0;
        #100;
        resetn = 1'b1;
        //$monitor("Time: %0t ns| tx_enb: %b | rx_enb: %b", $time, tx_enb, rx_enb);
        // One tx_enb period takes 5208 cycles * 20 ns = 104,160 ns.
        // Run for 250,000 ns (250 us) to see at least 2 full tx_enb pulses.
        #250000;
        $display("Simulation finished");
        $finish;
    end
endmodule