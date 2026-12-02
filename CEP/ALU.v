`timescale 1ns / 1ps

module ALU (
    input [31:0] a,
    input [31:0] b,
    input [3:0] alu_control,
    output reg [31:0] result,
    output zero
);
    always @(*) begin
        case (alu_control)
            4'b0000: result = a & b;                                        // AND / ANDI
            4'b0001: result = a | b;                                        // OR / ORI
            4'b0010: result = a + b;                                        // ADD / ADDI
            4'b0011: result = a ^ b;                                        // XOR / XORI
            4'b0100: result = a << b[4:0];                                  // SLL / SLLI
            4'b0101: result = a >> b[4:0];                                  // SRL / SRLI
            4'b0110: result = a - b;                                        // SUB / BEQ / BNE
            4'b0111: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;    // Signed SLT / SLTI / BLT / BGE
            4'b1000: result = $signed(a) >>> b[4:0];                        // SRA / SRAI (arithmetic right shift)
            4'b1001: result = (a < b) ? 32'd1 : 32'd0;                      // Unsigned SLTU / SLTIU / BLTU / BGEU
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);
endmodule