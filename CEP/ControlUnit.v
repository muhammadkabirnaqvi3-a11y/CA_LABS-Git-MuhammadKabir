`timescale 1ns / 1ps

module ControlUnit (
    input [6:0] opcode,
    output reg branch,
    output reg jump,
    output reg jalr,
    output reg mem_read,
    output reg [1:0] wb_sel,   // 00: ALU, 01: Mem/IO, 10: PC+4, 11: imm_ext (LUI)
    output reg [1:0] alu_op,   // 00: ADD, 01: Branch, 10: R-type, 11: I-type ALU
    output reg mem_write,
    output reg alu_src,
    output reg reg_write
);
    always @(*) begin
        branch    = 1'b0;
        jump      = 1'b0;
        jalr      = 1'b0;
        mem_read  = 1'b0;
        wb_sel    = 2'b00;
        alu_op    = 2'b00;
        mem_write = 1'b0;
        alu_src   = 1'b0;
        reg_write = 1'b0;

        case (opcode)
            7'b0110011: begin // R-type (ADD, SUB, AND, OR, SLT, XOR, SLL)
                reg_write = 1'b1;
                alu_op    = 2'b10;
                wb_sel    = 2'b00;
            end

            7'b0010011: begin // I-type ALU (ADDI, ANDI, ORI, SLLI)
                alu_src   = 1'b1;
                reg_write = 1'b1;
                alu_op    = 2'b11;
                wb_sel    = 2'b00;
            end

            7'b0000011: begin // Load (LW)
                alu_src   = 1'b1;
                mem_read  = 1'b1;
                reg_write = 1'b1;
                alu_op    = 2'b00;
                wb_sel    = 2'b01;
            end

            7'b0100011: begin // Store (SW)
                alu_src   = 1'b1;
                mem_write = 1'b1;
                alu_op    = 2'b00;
            end

            7'b1100011: begin // Branch (BEQ, BNE, BLT, BGE)
                branch    = 1'b1;
                alu_op    = 2'b01;
            end

            7'b0110111: begin // U-type (LUI)
                reg_write = 1'b1;
                wb_sel    = 2'b11;
            end

            7'b1101111: begin // J-type (JAL)
                jump      = 1'b1;
                reg_write = 1'b1;
                wb_sel    = 2'b10;
            end

            7'b1100111: begin // I-type Jump (JALR)
                jalr      = 1'b1;
                alu_src   = 1'b1;
                reg_write = 1'b1;
                alu_op    = 2'b00;
                wb_sel    = 2'b10;
            end

            default: begin
                // All control signals remain 0
            end
        endcase
    end
endmodule