`timescale 1ns/1ps
module uart_tx_tb;
    reg clk,reset;
    reg [7:0] data_in;
    wire enb;
    reg wr_enb;
    wire tx,busy;
    wire rx_enb;
    baud_rate_generator instance0(.clk(clk), .reset(reset), .tx_enb(enb), .rx_enb(rx_enb));
    uart_tx instance1(.clk(clk), .reset(reset), .data_in(data_in), .enb(enb), .wr_enb(wr_enb), .tx(tx), .busy(busy));
    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end
    task send_byte(input [7:0] byte_to_send);
        begin
            wait(!busy);
            @(posedge clk);
            data_in = byte_to_send;
            wr_enb = 1'b1;
            @(posedge clk);
            wr_enb = 1'b0;
            wait(busy);
            wait(!busy);
        end
    endtask
    initial begin
        $dumpfile("uart_tx_wave.vcd");
        $dumpvars(0, uart_tx_tb);
        reset   = 1'b1;
        data_in = 8'h00;
        wr_enb  = 1'b0;
        #100 reset = 1'b0;
        $display("[%0t ns] Sending byte 0x55", $time);
        send_byte(8'h55);
        $display("[%0t ns] Finished sending byte 0x55", $time);
        #200;
        $display("[%0t ns] Sending byte 0xA3", $time);
        send_byte(8'hA3);
        $display("[%0t ns] Finished sending byte 0xA3", $time);
        #200;
        $display("Simulation Complete");
        $finish;
    end
endmodule