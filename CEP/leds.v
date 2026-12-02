`timescale 1ns / 1ps

// Memory-Mapped LED Output Module (Address: 0x1000_0004)
module leds (
    input clk,
    input reset,
    input write_en,
    input read_en,
    input [31:0] write_data,
    output [31:0] read_data,
    output reg [15:0] led_out
);
    initial begin
        led_out = 16'b0;
    end

    always @(posedge clk or posedge reset) begin
        if (reset)
            led_out <= 16'b0;
        else if (write_en)
            led_out <= write_data[15:0];
    end

    assign read_data = read_en ? {16'b0, led_out} : 32'b0;
endmodule
