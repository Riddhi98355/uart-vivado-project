
module uart_rx_tb;

reg clk = 0;
reg rst = 1;
reg rx = 1;
reg clk_en = 0;
reg rdy_clr = 0;

wire [7:0] data_out;
wire rdy;

// DUT
uart_rx uut (
    .clk(clk),
    .rst(rst),
    .rx(rx),
    .rdy_clr(rdy_clr),
    .clk_en(clk_en),
    .rdy(rdy),
    .data_out(data_out)
);

// Clock (50 MHz)
always #10 clk = ~clk;

// 16x sampling clock enable
always #80 clk_en = ~clk_en;

// Task to send UART frame
task send_byte;
    input [7:0] data;
    integer i;
    begin
        rx = 0;  // start bit
        repeat (16) @(posedge clk_en);

        for (i = 0; i < 8; i = i + 1) begin
            rx = data[i];
            repeat (16) @(posedge clk_en);
        end

        rx = 1;  // stop bit
        repeat (16) @(posedge clk_en);
    end
endtask

initial begin
    #50 rst = 0;

    send_byte(8'b10101010);

    wait(rdy);

    #50 rdy_clr = 1;
    #20 rdy_clr = 0;

    #200 $stop;
end

endmodule



