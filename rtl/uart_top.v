module uart_top(
    input        clk,
    input        reset,
    // serial lines
    input        rx,
    output       tx,
    // user side: transmit
    input        wr_en,
    input  [7:0] wr_data,
    output       tx_full,
    output       tx_empty,
    // user side: receive (rd_data valid the cycle AFTER rd_en)
    input        rd_en,
    output [7:0] rd_data,
    output       rx_empty,
    output       rx_full
);
    wire tx_enb, rx_enb;

    baud_rate_generator baud_gen(
        .clk(clk), .reset(reset), .tx_enb(tx_enb), .rx_enb(rx_enb));

    // ---------------- TX path ----------------
    wire [7:0] tx_fifo_dout;
    wire        tx_fifo_rd_en;
    wire        tx_wr_enb;
    wire        tx_busy;

    fifo_sync tx_fifo(
        .clk(clk), .reset(reset),
        .wr_en(wr_en), .rd_en(tx_fifo_rd_en), .cs(1'b1),
        .data_in(wr_data), .data_out(tx_fifo_dout),
        .full(tx_full), .empty(tx_empty));

    localparam T_IDLE = 2'd0, T_FETCH = 2'd1, T_SEND = 2'd2, T_WAIT = 2'd3;
    reg [1:0] tx_state;

    always @(posedge clk) begin
        if (reset)
            tx_state <= T_IDLE;
        
        else case (tx_state)
            T_IDLE:  if (!tx_empty && !tx_busy) tx_state <= T_FETCH;
            T_FETCH: tx_state <= T_SEND;          // FIFO loads data_out at this edge
            T_SEND:  tx_state <= T_WAIT;          // uart_tx latches the byte at this edge
            T_WAIT:  if (!tx_busy) tx_state <= T_IDLE; // Wait until transmission completes
        endcase
    end

    assign tx_fifo_rd_en = (tx_state == T_FETCH);
    assign tx_wr_enb     = (tx_state == T_SEND);

    uart_tx uart_transmitter(
        .clk(clk), .reset(reset),
        .data_in(tx_fifo_dout[7:0]), .enb(tx_enb),
        .wr_enb(tx_wr_enb), .tx(tx), .busy(tx_busy));

    // ---------------- RX path ----------------
    wire [7:0]  rx_byte;
    wire        rx_rdy;
    wire        rx_store = rx_rdy && !rx_full;    // move byte into the FIFO
    wire [7:0] rx_fifo_dout;

    uart_rx uart_receiver(
        .clk(clk), .reset(reset),
        .rdy_clr(rx_store), .clk_enb(rx_enb), .rx(rx),
        .rdy(rx_rdy), .data_out(rx_byte));

    fifo_sync rx_fifo(
        .clk(clk), .reset(reset),
        .wr_en(rx_store), .rd_en(rd_en), .cs(1'b1),
        .data_in(rx_byte), .data_out(rx_fifo_dout),
        .full(rx_full), .empty(rx_empty));

    assign rd_data = rx_fifo_dout[7:0];
endmodule