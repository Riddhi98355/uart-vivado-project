
module uart_top(
input rst,
input [7:0] data_in,
input wr_en,
clk,
input rdy_clr,
output rdy_busy,
output [7:0] data_out
    );
    
    wire rx_clk_en; // colllecting output of baud rate genrator rx_enb signal
    wire tx_clk_en;// connecting output of baud rate generator tx_enb signal
    
    wire tx_temp; //connecting the output of tx model 
    
     baud_rate_gen bg(clk,rst,tsk_clk_en,rx_clk_en);
     uart_sender us(clk,wr_en,tx_clk_en,rst,data_in,tx_temp,busy);
     uart_receiver ur (clk,rst,tx_temp,rdy_clr,rx_clk_en,rdy,data_out);
    
endmodule
