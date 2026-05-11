



module uart_top_tb;

reg clk, rst;
reg [7:0] data_in;
reg wr_en;
reg rdy_clr;

wire rdy;
wire [7:0] dout;
wire busy;

// DUT instantiation (use named mapping to avoid mistakes)
uart_top dut (
    .clk(clk),
    .rst(rst),
    .wr_enb(wr_en),
    .data_in(data_in),
    .rdy_clr(rdy_clr),
    .rdy(rdy),
    .busy(busy),
    .data_out(dout)
);

// Initial values
initial begin
    clk = 0;
    rst = 1;
    data_in = 0;
    wr_en = 0;
    rdy_clr = 0;

    #20 rst = 0;   // release reset
end

// Clock generation (100 MHz)
always #5 clk = ~clk;

// Task to send a byte
task send_byte(input [7:0] din);
begin
    @(negedge clk);
    data_in = din;
    wr_en = 1'b1;

    @(negedge clk);
    wr_en = 1'b0;
end
endtask

// Task to clear ready signal
task clear_ready;
begin
    @(negedge clk);
    rdy_clr = 1'b1;

    @(negedge clk);
    rdy_clr = 1'b0;
end
endtask

// Test sequence
initial begin
    // Wait for reset release
    @(negedge rst);

    // Send ASCII 'A' = 0x41
    send_byte(8'h41);

    // Wait for transmission to finish
    wait(!busy);

    // Wait for receiver to assert ready
    wait(rdy);

    $display("Received data is %h", dout);

    clear_ready;

    #200;
    $finish;
end

endmodule
