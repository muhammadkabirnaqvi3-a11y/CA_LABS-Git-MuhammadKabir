`timescale 1ns / 1ps

// Pushbutton Synchronizer & Debouncer (100 MHz clock)
// Default DEBOUNCE_LIMIT = 1,000,000 -> 10 ms debounce window on FPGA
module debouncer #(
    parameter integer DEBOUNCE_LIMIT = 1_000_000
) (
    input wire clk,
    input wire pbin,
    output reg pbout = 1'b0
);
    reg sync1 = 1'b0;
    reg sync2 = 1'b0;
    reg [20:0] count = 21'd0;

    always @(posedge clk) begin
        sync1 <= pbin;
        sync2 <= sync1;

        if (sync2 == pbout) begin
            count <= 21'd0;
        end else begin
            if (count == DEBOUNCE_LIMIT - 1) begin
                pbout <= sync2;
                count <= 21'd0;
            end else begin
                count <= count + 21'd1;
            end
        end
    end
endmodule
