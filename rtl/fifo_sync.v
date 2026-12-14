module fifo_sync(input clk, rst_n, wr_en, rd_en, cs, input [31:0] data_in, output reg [31:0] data_out, output full, empty);
    reg[3:0 ] wr_ptr, rd_ptr;
    reg[31:0] fifo[0:7];

    always@(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            wr_ptr <= 4'b0;
            rd_ptr <= 4'b0;
        end 
        else begin
            if(wr_en && !full && cs) begin
                fifo[wr_ptr[2:0]] <= data_in;
                wr_ptr <= wr_ptr + 1;
            end
            if(rd_en && !empty && cs) begin
                data_out <= fifo[rd_ptr[2:0]];
                rd_ptr <= rd_ptr + 1;
            end
        end
    end
    assign empty = (wr_ptr == rd_ptr);
    assign full = (rd_ptr[3:0]=={~wr_ptr[3], wr_ptr[2:0]});
endmodule