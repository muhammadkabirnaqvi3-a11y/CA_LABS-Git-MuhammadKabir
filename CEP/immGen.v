`timescale 1ns / 1ps

module immGen (
    input [31:0] instr,
    output reg [31:0] imm_out
);
    always @(*) begin
        case (instr[6:0])
            7'b0010011, // I-type ALU (ADDI, ANDI)
            7'b0000011, // I-type Load (LW)
            7'b1100111: // I-type Jump (JALR)
                imm_out = {{20{instr[31]}}, instr[31:20]};

            7'b0100011: // S-type Store (SW)
                imm_out = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            7'b1100011: // B-type Branch (BEQ, BNE, BLT)
                imm_out = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};

            7'b0110111: // U-type (LUI - Extra Instruction 1)
                imm_out = {instr[31:12], 12'b0};

            7'b1101111: // J-type Jump (JAL)
                imm_out = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

            default:
                imm_out = 32'b0;
        endcase
    end
endmodule
