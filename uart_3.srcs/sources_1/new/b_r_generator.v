module baud_rate_gen #(
    parameter CLK_FREQ   = 50_000_000, // Hz
    parameter BAUD_RATE  = 9600,       // bits per second
    parameter OVERSAMPLE = 16          // for RX (typically 16)
)(
    input  wire clk,
    input  wire rst,
    output wire tx_tick,
    output wire rx_tick
);

    // Calculate divisors
    localparam integer TX_DIV = CLK_FREQ / BAUD_RATE;
    localparam integer RX_DIV = CLK_FREQ / (BAUD_RATE * OVERSAMPLE);

    // Counters
    reg [$clog2(TX_DIV):0] tx_counter = 0;
    reg [$clog2(RX_DIV):0] rx_counter = 0;

    // TX baud generator
    always @(posedge clk or posedge rst) begin
        if (rst)
            tx_counter <= 0;
        else if (tx_counter == TX_DIV - 1)
            tx_counter <= 0;
        else
            tx_counter <= tx_counter + 1'b1;
    end

    // RX baud generator (oversampling)
    always @(posedge clk or posedge rst) begin
        if (rst)
            rx_counter <= 0;
        else if (rx_counter == RX_DIV - 1)
            rx_counter <= 0;
        else
            rx_counter <= rx_counter + 1'b1;
    end

    // Tick outputs (1 clock pulse)
    assign tx_tick = (tx_counter == 0);
    assign rx_tick = (rx_counter == 0);

endmodule