`timescale 1ns / 1ps



module uart_rx(
    input clk,
    input rst,
    input rx,
    input rdy_clr,
    input clk_en,              // 16x baud tick
    output reg rdy,
    output reg [7:0] data_out
);

// States
parameter START = 2'b00;
parameter DATA  = 2'b01;
parameter STOP  = 2'b10;

reg [1:0] state;
reg [3:0] sample;             // counts 0-15 (16x sampling)
reg [2:0] index;
reg [7:0] temp_register;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= START;
        sample <= 0;
        index <= 0;
        temp_register <= 0;
        data_out <= 0;
        rdy <= 0;
    end else begin

        // clear ready flag externally
        if (rdy_clr)
            rdy <= 0;

        if (clk_en) begin
            case (state)

            // 🔹 Detect start bit
            START: begin
                if (rx == 0) begin
                    sample <= sample + 1'b1;

                    // middle of start bit
                    if (sample == 4'd7) begin
                        sample <= 0;
                        index <= 0;
                        state <= DATA;
                    end
                end else begin
                    sample <= 0;
                end
            end

            // 🔹 Receive 8 data bits
            DATA: begin
                sample <= sample + 1'b1;

                if (sample == 4'd7) begin
                    temp_register[index] <= rx;

                    if (index == 3'd7)
                        state <= STOP;
                    else
                        index <= index + 1'b1;
                end

                if (sample == 4'd15)
                    sample <= 0;
            end

            // 🔹 Stop bit
            STOP: begin
                sample <= sample + 1'b1;

                if (sample == 4'd15) begin
                    data_out <= temp_register;
                    rdy <= 1'b1;
                    state <= START;
                    sample <= 0;
                end
            end

            default: state <= START;

            endcase
        end
    end
end

endmodule
