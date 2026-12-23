//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:37:03
// Design Name: 
// Module Name: forwarding_unit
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

module forwarding_unit (
    // Source registers currently in the EX stage
    input  wire [4:0] ex_rs1,
    input  wire [4:0] ex_rs2,

    // Destination register and Write Enable from EX/MEM pipeline register
    input  wire [4:0] mem_rd,
    input  wire       mem_reg_write,

    // Destination register and Write Enable from MEM/WB pipeline register
    input  wire [4:0] wb_rd,
    input  wire       wb_reg_write,

    // Forwarding select signals to the ALU muxes
    // 00: No forwarding (use regfile)
    // 10: Forward from EX/MEM
    // 01: Forward from MEM/WB
    output reg  [1:0] forward_a,
    output reg  [1:0] forward_b
);

    always @(*) begin
        // --- Forward A (rs1) ---
        // Priority 1: EX/MEM hazard (closest instruction)
        if (mem_reg_write && (mem_rd != 5'd0) && (mem_rd == ex_rs1)) begin
            forward_a = 2'b10;
        end
        // Priority 2: MEM/WB hazard (instruction before that)
        else if (wb_reg_write && (wb_rd != 5'd0) && (wb_rd == ex_rs1)) begin
            forward_a = 2'b01;
        end
        // Default: no forwarding
        else begin
            forward_a = 2'b00;
        end

        // --- Forward B (rs2) ---
        if (mem_reg_write && (mem_rd != 5'd0) && (mem_rd == ex_rs2)) begin
            forward_b = 2'b10;
        end
        else if (wb_reg_write && (wb_rd != 5'd0) && (wb_rd == ex_rs2)) begin
            forward_b = 2'b01;
        end
        else begin
            forward_b = 2'b00;
        end
    end

endmodule
