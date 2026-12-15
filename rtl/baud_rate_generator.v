module baud_rate_generator(input clk, input reset,output tx_enb, output rx_enb);
    reg[12:0] counter_tx;
    reg[9:0] counter_rx;
    assign tx_enb = (counter_tx == 13'd0) ? 1'b1 : 1'b0;
    assign rx_enb = (counter_rx == 10'd0) ? 1'b1 : 1'b0;
    always @(posedge clk) begin
        if(reset) begin
            counter_tx <= 13'd0;
            counter_rx <= 10'd0;
        end
        else if(counter_tx == 13'd5207) begin
            counter_tx <= 13'd0;
        end else begin
            counter_tx <= counter_tx + 1'b1;
        end
    end
    always @(posedge clk) begin
        if(counter_rx == 10'd324) begin
            counter_rx <= 10'd0;
        end else begin
            counter_rx <= counter_rx + 1'b1;
        end
    end
    
endmodule