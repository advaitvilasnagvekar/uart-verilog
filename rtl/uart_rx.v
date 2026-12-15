module uart_rx(input clk, reset, rdy_clr, clk_enb, rx, output reg rdy, output reg[7:0] data_out);
    parameter START=2'b00, DATA=2'b01, STOP=2'b10;
    reg[1:0] state;
    reg[3:0] sample;
    reg[3:0] index;
    reg[7:0] temp_register;

    always@(posedge clk) begin
        if(reset) begin
            state<=START;
            rdy<=1'b0;
            data_out<=8'd0;
        end
    end
    
    always@(posedge clk) begin
        if(rdy_clr) rdy<=1'b0;

        if(clk_enb) begin
            case(state)
                START: begin
                    if (rx == 1'b0) begin
                        if (sample == 4'd15) begin
                            state <= DATA;
                            sample <= 4'd0;
                            index <= 4'd0;
                            temp_register <= 8'd0;
                        end 
                        else begin
                            sample <= sample + 4'd1;
                        end
                    end 
                    else begin
                        sample <= 4'd0;
                    end
                end
                DATA:begin
                    sample<=sample+4'd1;
                    if(sample==4'd8) begin
                        temp_register[index]<=rx;
                        index<=index+4'd1;
                    end
                    if(index==4'd8 & sample==4'd15) begin
                        state<=STOP;
                    end  
                end
                
                STOP: begin
                    if (sample == 4'd7) begin
                        state    <= START;
                        rdy      <= 1'b1;
                        data_out <= temp_register;
                        sample   <= 4'd0;
                    end else begin
                        sample <= sample + 4'd1;
                    end
                end
                default:begin
                    state<=START;
                end
            endcase
        end
    end
endmodule