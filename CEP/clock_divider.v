`timescale 1ns / 1ps

// Clock Divider: 100 MHz Basys 3 board clock -> 1 MHz processor clock
// 100 MHz / (2 * HALF_PERIOD) = 1 MHz when HALF_PERIOD = 50
module clock_divider #(
    parameter integer HALF_PERIOD = 50
) (
    input wire clk_in,    // 100 MHz board clock
    input wire rst,       // Synchronous reset (optional)
    output reg clk_out = 1'b0
);
    localparam integer MAX_COUNT = HALF_PERIOD - 1;
    reg [15:0] count = 16'd0;

    always @(posedge clk_in) begin
        if (rst) begin
            count   <= 16'd0;
            clk_out <= 1'b0;
        end else if (count == MAX_COUNT) begin
            count   <= 16'd0;
            clk_out <= ~clk_out;
        end else begin
            count   <= count + 16'd1;
        end
    end
endmodule
