`timescale 1ns / 1ps


module uart_tx_tb;

reg clk = 0;
reg rst = 1;
reg wr_enb = 0;
reg enb = 0;
reg [7:0] data_in;

wire tx;
wire busy;

// Instantiate DUT
uart_tx uut (
    .clk(clk),
    .rst(rst),
    .wr_enb(wr_enb),
    .enb(enb),
    .data_in(data_in),
    .tx(tx),
    .busy(busy)
);

// Clock generation
always #10 clk = ~clk;  // 50 MHz

// Simulate baud tick (slow enable)
always #160 enb = ~enb;

initial begin
    // Reset
    #50 rst = 0;

    // Send data
    #20;
    data_in = 8'b10101010;
    wr_enb = 1;
    #20;
    wr_enb = 0;

    #5000;
    $stop;
end

endmodule

