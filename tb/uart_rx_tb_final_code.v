`timescale 1ns/1ps
module uart_rx_tb_final_code;
    reg clk;
    reg reset;
    wire tx_enb;
    wire rx_enb;
    reg wr_enb;
    reg[7:0] data_in;
    wire busy;
    wire tx;
    reg rdy_clr;
    wire rdy;
    wire[7:0] data_out;
    baud_rate_generator baud_rate_gen(.clk(clk), .reset(reset), .tx_enb(tx_enb), .rx_enb(rx_enb));
    uart_tx uart_transmitter(.clk(clk), .reset(reset), .data_in(data_in), .enb(tx_enb), .wr_enb(wr_enb), .tx(tx), .busy(busy));
    uart_rx uart_receiver(.clk(clk), .reset(reset), .rdy_clr(rdy_clr), .clk_enb(rx_enb), .rx(tx), .rdy(rdy), .data_out(data_out));
     initial begin
        clk=1'b0;
        forever #10 clk=~clk;
     end

     task send_and_verify(input[7:0] byte_to_send);
        begin
            wait(!busy);
            @(posedge clk);
            data_in <= byte_to_send;
            wr_enb <= 1'b1;
            @(posedge clk);
            wr_enb <= 1'b0;
            $display("[%0t ns] TX Sending: 0x%h", $time, byte_to_send);
            wait(rdy);
            @(posedge clk);
            if(data_out == byte_to_send) begin
                $display("[%0t ns] RX Received: 0x%h (Match)", $time, data_out);
            end else begin
                $display("[%0t ns] RX Received: 0x%h (Mismatch! Expected: 0x%h)", $time, data_out, byte_to_send);
            end
            rdy_clr <= 1'b1;
            @(posedge clk);
            rdy_clr <= 1'b0;

            wait(!busy);
        end
     endtask

     initial begin
        $dumpfile("uart_rx_tb.vcd");
        $dumpvars(0, uart_rx_tb_final_code);
        reset = 1'b1;
        wr_enb = 1'b0;
        rdy_clr = 1'b0;
        data_in = 8'd0;
        #100;
        reset = 1'b0;

        // Test sending and receiving bytes
        #100 send_and_verify(8'hA5);
        #500 send_and_verify(8'h3C);
        #500 send_and_verify(8'hFF);
        #500 send_and_verify(8'h00);
        #500 send_and_verify(8'h7E);
        #1000;
        $display("[%0t ns] All tests completed.", $time);
        $finish;
     end
endmodule