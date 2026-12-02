`timescale 1ns / 1ps

// Memory-Mapped I/O Address Decoder
// Memory Map:
//   0x0000_0000 - 0x0000_03FF : Data Memory (RAM & Stack, 256 words)
//   0x1000_0000               : Switches (Read-only, sw[15:0])
//   0x1000_0004               : LEDs (Read/Write, leds[15:0])
//   0x1000_0008               : Soft-Reset Button (Read-only, btn)
module AddressDecoder (
    input [31:0] address,
    input mem_read,
    input mem_write,
    output ram_read_en,
    output ram_write_en,
    output sw_read_en,
    output led_read_en,
    output led_write_en,
    output rst_btn_read_en,
    output reg [1:0] read_sel  // 00: RAM, 01: Switches, 10: LEDs, 11: Soft-Reset Button
);
    wire ram_sel = (address[31:10] == 22'b0);
    wire sw_sel  = (address == 32'h1000_0000);
    wire led_sel = (address == 32'h1000_0004);
    wire btn_sel = (address == 32'h1000_0008);

    assign ram_read_en     = mem_read  & ram_sel;
    assign ram_write_en    = mem_write & ram_sel;
    assign sw_read_en      = mem_read  & sw_sel;
    assign led_read_en     = mem_read  & led_sel;
    assign led_write_en    = mem_write & led_sel;
    assign rst_btn_read_en = mem_read  & btn_sel;

    always @(*) begin
        if (sw_sel)
            read_sel = 2'b01;
        else if (led_sel)
            read_sel = 2'b10;
        else if (btn_sel)
            read_sel = 2'b11;
        else
            read_sel = 2'b00;
    end
endmodule
