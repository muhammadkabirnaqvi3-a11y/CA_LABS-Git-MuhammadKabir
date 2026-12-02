`timescale 1ns / 1ps

module InstructionMemory #(
    parameter MEM_FILE = "machine_code.hex"
) (
    input [31:0] address,
    output [31:0] instruction
);
    reg [31:0] memory [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'h00000013; // NOP (addi x0, x0, 0)
        $readmemh(MEM_FILE, memory);
    end

    assign instruction = memory[address[9:2]]; // Word-aligned fetch (256 instructions)
endmodule
