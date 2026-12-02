`timescale 1ns / 1ps

module ALUControl (
    input [1:0] alu_op,
    input [3:0] funct_bits, // {instr[30], instr[14:12]}
    output reg [3:0] alu_control
);
    always @(*) begin
        case (alu_op)
            2'b00: begin // LW, SW, JALR address calculation
                alu_control = 4'b0010; // ADD
            end

            2'b01: begin // B-type Branch instructions (BEQ, BNE, BLT, BGE, BLTU, BGEU)
                case (funct_bits[2:0])
                    3'b000, 3'b001: alu_control = 4'b0110; // SUB (BEQ, BNE)
                    3'b100, 3'b101: alu_control = 4'b0111; // Signed SLT (BLT, BGE)
                    3'b110, 3'b111: alu_control = 4'b1001; // Unsigned SLTU (BLTU, BGEU)
                    default:        alu_control = 4'b0110;
                endcase
            end

            2'b10: begin // R-type ALU instructions (ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND)
                case (funct_bits[2:0])
                    3'b000:  alu_control = funct_bits[3] ? 4'b0110 : 4'b0010; // SUB or ADD
                    3'b001:  alu_control = 4'b0100; // SLL
                    3'b010:  alu_control = 4'b0111; // SLT (signed)
                    3'b011:  alu_control = 4'b1001; // SLTU (unsigned)
                    3'b100:  alu_control = 4'b0011; // XOR
                    3'b101:  alu_control = funct_bits[3] ? 4'b1000 : 4'b0101; // SRA or SRL
                    3'b110:  alu_control = 4'b0001; // OR
                    3'b111:  alu_control = 4'b0000; // AND
                endcase
            end

            2'b11: begin // I-type ALU instructions (ADDI, SLLI, SLTI, SLTIU, XORI, SRLI, SRAI, ORI, ANDI)
                case (funct_bits[2:0])
                    3'b000:  alu_control = 4'b0010; // ADDI (ADD)
                    3'b001:  alu_control = 4'b0100; // SLLI (SLL)
                    3'b010:  alu_control = 4'b0111; // SLTI (signed)
                    3'b011:  alu_control = 4'b1001; // SLTIU (unsigned)
                    3'b100:  alu_control = 4'b0011; // XORI
                    3'b101:  alu_control = funct_bits[3] ? 4'b1000 : 4'b0101; // SRAI or SRLI
                    3'b110:  alu_control = 4'b0001; // ORI (OR)
                    3'b111:  alu_control = 4'b0000; // ANDI (AND)
                endcase
            end

            default: alu_control = 4'b0010;
        endcase
    end
endmodule