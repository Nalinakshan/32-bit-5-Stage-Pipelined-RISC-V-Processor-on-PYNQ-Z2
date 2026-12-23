//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 17:18:51
// Design Name: 
// Module Name: pynq_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module pynq_top (
    input  wire clk,       
    input  wire rst_btn,   
    output wire [3:0] led  
);

    reg [1:0] clk_div;
    always @(posedge clk) begin
        clk_div <= clk_div + 1;
    end
    wire core_clk = clk_div[1];

    reg [1:0] rst_sync;
    always @(posedge core_clk) begin
        // NOTE: If the CPU is stuck in reset, we may need to invert this to ~rst_btn
        rst_sync <= {rst_sync[0], rst_btn};
    end
    wire core_rst = rst_sync[1];

    wire [31:0] pc_dbg, alu_dbg, wb_data_dbg, x6_dbg;
    wire [4:0]  wb_rd_dbg;
    wire        wb_we_dbg;

    riscv_core core (
        .clk(core_clk), 
        .rst(core_rst),
        .pc_debug(pc_dbg),
        .alu_result_debug(alu_dbg),
        .wb_data_debug(wb_data_dbg),
        .wb_rd_debug(wb_rd_dbg),
        .wb_reg_write_debug(wb_we_dbg),
        .x6_debug(x6_dbg)
    );

    // =====================================================
    // DIAGNOSTIC MODE
    // =====================================================
    // Uncomment ONE of these lines at a time to test the hardware
    
    // Test 1: Are the LED pins correct? (Should light up 1101)
    // assign led = 4'b1101; 
    
    // Test 2: Is the reset button active-high or active-low?
    // (Press the button: if LEDs turn ON when pressed, it's active-high)
    // (If LEDs turn OFF when pressed, it's active-low)
    // assign led = {4{rst_btn}}; 
    
    // Test 3: Read the CPU's x6 register (Normal operation)
    assign led = x6_dbg[3:0];

endmodule
