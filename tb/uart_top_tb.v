`timescale 1ns / 1ps
module uart_top_tb;
    localparam NBYTES = 12;

    reg        clk = 0, reset = 1, wr_en = 0, rd_en = 0;
    reg  [7:0] wr_data = 0;
    wire [7:0] rd_data;
    wire       tx, tx_full, tx_empty, rx_full, rx_empty;

    uart_top dut(
        .clk(clk), .reset(reset),
        .rx(tx), .tx(tx),                       // loopback
        .wr_en(wr_en), .wr_data(wr_data),
        .tx_full(tx_full), .tx_empty(tx_empty),
        .rd_en(rd_en), .rd_data(rd_data),
        .rx_empty(rx_empty), .rx_full(rx_full));

    always #10 clk = ~clk;

    reg [7:0] expected [0:NBYTES-1];
    integer i, errors = 0, received = 0;
    reg rd_pending = 0;

    // reader: request a pop, then check the data one cycle later
    always @(negedge clk) begin
        if (rd_pending) begin
            if (received >= NBYTES) begin
                $display("ERROR: unexpected extra byte %h", rd_data);
                errors = errors + 1;
            end else if (rd_data !== expected[received]) begin
                $display("ERROR: byte %0d: got %h, expected %h",
                         received, rd_data, expected[received]);
                errors = errors + 1;
            end else
                $display("OK: byte %0d = %h", received, rd_data);
            received   = received + 1;
            rd_en      = 0;
            rd_pending = 0;
        end else if (!reset && !rx_empty) begin
            rd_en      = 1;
            rd_pending = 1;
        end
    end

    // watchdog
    initial begin
        #200_000_000;
        $display("FAIL: timeout, only %0d of %0d bytes received", received, NBYTES);
        $finish;
    end

    initial begin
        $dumpfile("uart_top_waveforms.vcd");
        $dumpvars(0, uart_top_tb);
        for (i = 0; i < NBYTES; i = i + 1) expected[i] = i * 37 + 5;

        repeat (5) @(negedge clk);
        reset = 0;
        repeat (5) @(negedge clk);

        // burst write, pausing whenever the TX FIFO is full
        i = 0;
        while (i < NBYTES) begin
            @(negedge clk);
            if (!tx_full) begin
                wr_en   = 1;
                wr_data = expected[i];
                i = i + 1;
            end else
                wr_en = 0;
        end
        @(negedge clk);
        wr_en = 0;

        wait (received == NBYTES);
        repeat (20) @(negedge clk);

        if (errors == 0 && tx_empty && rx_empty)
            $display("PASS: %0d bytes sent and received in order", NBYTES);
        else
            $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule