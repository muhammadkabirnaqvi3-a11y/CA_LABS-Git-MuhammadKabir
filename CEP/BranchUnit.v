`timescale 1ns / 1ps

module BranchUnit (
    input branch,
    input [2:0] funct3,
    input zero,
    input slt_lt,          // ALU less-than flag (alu_result[0] from SLT or SLTU)
    output reg take_branch
);
    always @(*) begin
        take_branch = 1'b0;
        if (branch) begin
            case (funct3)
                3'b000:  take_branch = zero;    // BEQ
                3'b001:  take_branch = ~zero;   // BNE
                3'b100:  take_branch = slt_lt;  // BLT  (signed)
                3'b101:  take_branch = ~slt_lt; // BGE  (signed)
                3'b110:  take_branch = slt_lt;  // BLTU (unsigned)
                3'b111:  take_branch = ~slt_lt; // BGEU (unsigned)
                default: take_branch = 1'b0;
            endcase
        end
    end
endmodule