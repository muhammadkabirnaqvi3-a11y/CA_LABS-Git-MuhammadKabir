`timescale 1ns / 1ps

// Memory-Mapped Switch Input Module (Address: 0x1000_0000)
module switches (
    input [15:0] sw_in,
    input read_en,
    output [31:0] read_data
);
    assign read_data = read_en ? {16'b0, sw_in} : 32'b0;
endmodule
