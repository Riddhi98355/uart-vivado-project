`timescale 1ns / 1ps


module uart_tx(
    input clk, 
    input rst,
    input wr_enb,
    input enb,              // baud tick (from baud generator)
    input [7:0] data_in,
    output reg tx,
    output busy
);

// State encoding
parameter idle_state  = 2'b00;
parameter start_state = 2'b01;
parameter data_state  = 2'b10;
parameter stop_state  = 2'b11;

reg [7:0] data;
reg [2:0] index;
reg [1:0] state;

// Reset + default behavior
always @(posedge clk or posedge rst) begin
    if (rst) begin
        tx    <= 1'b1;       // idle line is HIGH
        state <= idle_state;
        index <= 3'b000;
        data  <= 8'b0;
    end 
    else begin
        case (state)

        // IDLE STATE
        idle_state: begin
            tx <= 1'b1;
            if (wr_enb) begin
                state <= start_state;
                data  <= data_in;
                index <= 3'b000;
            end
        end

        // START BIT
        start_state: begin
            if (enb) begin
                tx    <= 1'b0;   // start bit
                state <= data_state;
            end
        end

        // DATA BITS
        data_state: begin
            if (enb) begin
                tx <= data[index];
                if (index == 3'd7)
                    state <= stop_state;
                else
                    index <= index + 1'b1;
            end
        end

        // STOP BIT
        stop_state: begin
            if (enb) begin
                tx    <= 1'b1;   // stop bit
                state <= idle_state;
            end
        end

        default: begin
            state <= idle_state;
            tx    <= 1'b1;
        end

        endcase
    end
end

assign busy = (state != idle_state);

endmodule
