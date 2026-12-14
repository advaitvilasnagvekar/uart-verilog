module fifo_sync_tb;
    reg clk, rst_n, wr_en, rd_en, cs;
    reg [31:0] data_in;
    wire [31:0] data_out;
    wire full, empty;
    fifo_sync dut(clk, rst_n, wr_en, rd_en, cs, data_in, data_out, full, empty);

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task write_data(input [31:0] data);
        begin
            @(posedge clk);
            cs = 1;
            wr_en = 1;
            data_in = data;
            $display($time, " Writing data: %0d", data_in);
            @(posedge clk);
            cs=1;
            wr_en = 0;
        end
    endtask

    task read_data();
        begin
            @(posedge clk);
            cs = 1;
            rd_en = 1;
            @(posedge clk);
            cs=1;
            rd_en = 0;
            $display($time, " Reading data: %0d", data_out);
        end
    endtask

    initial begin
        $dumpfile("fifo_sync_waveforms.vcd");
        $dumpvars(0, fifo_sync_tb);
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        cs = 0;
        data_in = 32'b0;

        @(posedge clk);
        rst_n = 1;

        // Write data to FIFO
        #10 write_data(32'd10);
        #10 write_data(32'd20);
        #10 write_data(32'd30);
        #10 write_data(32'd40);
        #10 write_data(32'd50);
        #10 write_data(32'd60);
        #10 write_data(32'd70);
        #10 write_data(32'd80);

        // Read data from FIFO
        #10 read_data();
        #10 read_data();
        #10 read_data();
        #10 read_data();
        #10 read_data();
        #10 read_data();
        #10 read_data();
        #10 read_data();

        #40 $finish;
    end
endmodule