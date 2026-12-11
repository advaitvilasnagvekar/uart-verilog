module uart_tx(input clk, input reset, input[7:0] data_in, input enb, input wr_enb, output reg tx, output busy);
    reg[7:0] data;
    reg[1:0] state;
    reg[2:0] counter;
    parameter IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;
    assign busy = (state != IDLE);

    always@(posedge clk)begin
        if(reset)begin
            state<=IDLE;
            tx<=1'b1;
        end
    end
    
    always@(posedge clk)begin
        case(state)
            IDLE:begin
                if(wr_enb)begin
                    state<=START;
                    data<=data_in;
                    counter<=3'b000;
                end
                else state<=IDLE;
            end
            START:begin
                if(enb)begin
                    tx<=1'b0;
                    state<=DATA;
                end
                else state<=START;
            end
            DATA:begin
                if(enb)begin
                    if(counter==3'b111)begin
                        state<=STOP;

                    end
                    else begin
                        counter<=counter+1;
                    end
                    tx<=data[counter];
                end
                else state<=DATA;
            end
            STOP:begin
                if(enb)begin
                    tx<=1'b1;
                    state<=IDLE;
                end
                else state<=STOP;
            end
            default:begin
                state<=IDLE;
                tx<=1'b1;
            end
        endcase
    end
endmodule