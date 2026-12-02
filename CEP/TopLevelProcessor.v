`timescale 1ns / 1ps

module TopLevelProcessor #(
    parameter MEM_FILE = "machine_code.hex"
) (
    input clk,
    input reset,
    input [15:0] sw_in,
    input soft_rst_in,
    output [15:0] leds_out,
    // Observation ports for simulation & debugging
    output [31:0] result_out,
    output [31:0] pc_out,
    output [31:0] instr_out,
    output mem_write_out,
    output [31:0] write_data_out
);
    // PC & Instruction Fetch wires
    wire [31:0] pc, next_pc, pc_plus_4, branch_target, branch_or_pc4, jalr_target, instr;

    // Datapath wires
    wire [31:0] read_data1, read_data2, imm_ext, alu_in2, alu_result;
    wire [3:0]  alu_control;

    // Control signals
    wire branch, jump, jalr, mem_read, mem_write, alu_src, reg_write;
    wire [1:0] wb_sel, alu_op;
    wire zero, take_branch;

    // Memory & MMIO wires
    wire ram_read_en, ram_write_en, sw_read_en, led_read_en, led_write_en, rst_btn_read_en;
    wire [1:0]  read_sel;
    wire [31:0] ram_read_data, sw_read_data, led_read_data;
    reg  [31:0] mem_io_read_data;
    reg  [31:0] wb_data;

    // Observation outputs
    assign result_out     = alu_result;
    assign pc_out         = pc;
    assign instr_out      = instr;
    assign mem_write_out  = mem_write;
    assign write_data_out = read_data2;

    // =========================================================================
    // 1. Instruction Fetch & Next-PC Logic
    // =========================================================================
    ProgramCounter PC_Inst (
        .clk(clk),
        .reset(reset),
        .pc_in(next_pc),
        .pc_out(pc)
    );

    InstructionMemory #(
        .MEM_FILE(MEM_FILE)
    ) IM_Inst (
        .address(pc),
        .instruction(instr)
    );

    pcAdder PC_Add_Inst (
        .pc(pc),
        .pc_next(pc_plus_4)
    );

    branchAdder Branch_Add_Inst (
        .pc(pc),
        .imm(imm_ext),
        .branch_target(branch_target)
    );

    assign jalr_target = {alu_result[31:1], 1'b0};

    mux2 #(32) Branch_Jump_Mux (
        .d0(pc_plus_4),
        .d1(branch_target),
        .sel(take_branch | jump),
        .y(branch_or_pc4)
    );

    mux2 #(32) PC_Mux (
        .d0(branch_or_pc4),
        .d1(jalr_target),
        .sel(jalr),
        .y(next_pc)
    );

    // =========================================================================
    // 2. Decode, Control, Register File, and Immediate Generator
    // =========================================================================
    ControlUnit Ctrl_Inst (
        .opcode(instr[6:0]),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .mem_read(mem_read),
        .wb_sel(wb_sel),
        .alu_op(alu_op),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .reg_write(reg_write)
    );

    RegisterFile Reg_Inst (
        .clk(clk),
        .reset(reset),
        .reg_write(reg_write),
        .rs1(instr[19:15]),
        .rs2(instr[24:20]),
        .rd(instr[11:7]),
        .write_data(wb_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    immGen Imm_Inst (
        .instr(instr),
        .imm_out(imm_ext)
    );

    // =========================================================================
    // 3. Execute: ALU, ALU Control, and Branch Unit
    // =========================================================================
    mux2 #(32) ALU_Mux (
        .d0(read_data2),
        .d1(imm_ext),
        .sel(alu_src),
        .y(alu_in2)
    );

    ALUControl ALU_Ctrl_Inst (
        .alu_op(alu_op),
        .funct_bits({instr[30], instr[14:12]}),
        .alu_control(alu_control)
    );

    ALU ALU_Inst (
        .a(read_data1),
        .b(alu_in2),
        .alu_control(alu_control),
        .result(alu_result),
        .zero(zero)
    );

    BranchUnit Branch_Inst (
        .branch(branch),
        .funct3(instr[14:12]),
        .zero(zero),
        .slt_lt(alu_result[0]),
        .take_branch(take_branch)
    );

    // =========================================================================
    // 4. Memory & Memory-Mapped I/O Subsystem
    // =========================================================================
    AddressDecoder AddrDec_Inst (
        .address(alu_result),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .ram_read_en(ram_read_en),
        .ram_write_en(ram_write_en),
        .sw_read_en(sw_read_en),
        .led_read_en(led_read_en),
        .led_write_en(led_write_en),
        .rst_btn_read_en(rst_btn_read_en),
        .read_sel(read_sel)
    );

    DataMemory DataMem_Inst (
        .clk(clk),
        .mem_read(ram_read_en),
        .mem_write(ram_write_en),
        .address(alu_result),
        .write_data(read_data2),
        .read_data(ram_read_data)
    );

    switches Switch_IO_Inst (
        .sw_in(sw_in),
        .read_en(sw_read_en),
        .read_data(sw_read_data)
    );

    leds LED_IO_Inst (
        .clk(clk),
        .reset(reset),
        .write_en(led_write_en),
        .read_en(led_read_en),
        .write_data(read_data2),
        .read_data(led_read_data),
        .led_out(leds_out)
    );

    always @(*) begin
        case (read_sel)
            2'b00:   mem_io_read_data = ram_read_data;
            2'b01:   mem_io_read_data = sw_read_data;
            2'b10:   mem_io_read_data = led_read_data;
            2'b11:   mem_io_read_data = rst_btn_read_en ? {31'b0, soft_rst_in} : 32'b0;
            default: mem_io_read_data = 32'b0;
        endcase
    end

    // =========================================================================
    // 5. Write-Back Multiplexer (4-to-1)
    // =========================================================================
    always @(*) begin
        case (wb_sel)
            2'b00:   wb_data = alu_result;       // R-type, I-type ALU (ADDI, ANDI)
            2'b01:   wb_data = mem_io_read_data; // LW (RAM / MMIO)
            2'b10:   wb_data = pc_plus_4;        // JAL, JALR
            2'b11:   wb_data = imm_ext;          // LUI (Extra Instruction 1)
            default: wb_data = 32'b0;
        endcase
    end

endmodule
