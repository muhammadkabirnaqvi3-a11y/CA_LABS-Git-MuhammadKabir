`timescale 1ns / 1ps

// Top-Level FPGA Integration Module for Basys 3
// Runs the RV32I processor at 1 MHz with Memory-Mapped Switches, LEDs, and Soft-Reset
module Top_FSM #(
    parameter integer CLK_HALF_PERIOD = 50,         // 100 MHz -> 1 MHz exact
    parameter integer DEBOUNCE_LIMIT  = 1_000_000,  // 10 ms at 100 MHz
    parameter MEM_FILE                = "machine_code.hex"
) (
    input  wire        clk,          // 100 MHz Basys 3 oscillator (W5)
    input  wire        reset_btn,    // Hardware master reset pushbutton (BTNC - U18)
    input  wire        soft_rst_btn, // Memory-mapped soft-reset pushbutton (BTNU - T18)
    input  wire [15:0] sw,           // 16 slide switches (SW0 - SW15)
    output wire [15:0] leds          // 16 LEDs (LD0 - LD15)
);
    wire cpu_clk;
    wire rst_debounced;
    wire soft_rst_debounced;

    // 2-stage synchronizer for slide switches into the 1 MHz CPU clock domain
    reg [15:0] sw_sync1 = 16'b0;
    reg [15:0] sw_sync2 = 16'b0;

    // Debug/observation wires from core
    wire [31:0] alu_result;
    wire [31:0] pc_val;
    wire [31:0] instruction;
    wire        mem_write;
    wire [31:0] write_data;

    // 1. Free-running 1 MHz Clock Divider (kept running during reset for clean sync resets)
    clock_divider #(
        .HALF_PERIOD(CLK_HALF_PERIOD)
    ) clk_div_inst (
        .clk_in(clk),
        .rst(1'b0),
        .clk_out(cpu_clk)
    );

    // 2. Pushbutton Debouncers (100 MHz clock domain)
    debouncer #(
        .DEBOUNCE_LIMIT(DEBOUNCE_LIMIT)
    ) debounce_rst (
        .clk(clk),
        .pbin(reset_btn),
        .pbout(rst_debounced)
    );

    debouncer #(
        .DEBOUNCE_LIMIT(DEBOUNCE_LIMIT)
    ) debounce_soft_rst (
        .clk(clk),
        .pbin(soft_rst_btn),
        .pbout(soft_rst_debounced)
    );

    // Synchronize switches to cpu_clk
    always @(posedge cpu_clk) begin
        sw_sync1 <= sw;
        sw_sync2 <= sw_sync1;
    end

    // 3. Integrated Single-Cycle RV32I Processor Core (1 MHz)
    TopLevelProcessor #(
        .MEM_FILE(MEM_FILE)
    ) core (
        .clk(cpu_clk),
        .reset(rst_debounced),
        .sw_in(sw_sync2),
        .soft_rst_in(soft_rst_debounced),
        .leds_out(leds),
        .result_out(alu_result),
        .pc_out(pc_val),
        .instr_out(instruction),
        .mem_write_out(mem_write),
        .write_data_out(write_data)
    );

endmodule
