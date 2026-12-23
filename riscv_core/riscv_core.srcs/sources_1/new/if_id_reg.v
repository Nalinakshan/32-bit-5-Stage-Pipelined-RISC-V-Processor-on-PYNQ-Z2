//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:44:33
// Design Name: 
// Module Name: if_id_reg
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

module if_id_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall,    // Freeze current values
    input  wire        flush,    // Clear to NOP (0)
    
    input  wire [31:0] pc_in,
    input  wire [31:0] instr_in,
    
    output reg  [31:0] pc_out,
    output reg  [31:0] instr_out
);

    always @(posedge clk) begin
        if (rst || flush) begin
            pc_out    <= 32'd0;
            instr_out <= 32'h00000013; // NOP (addi x0, x0, 0)
        end 
        else if (!stall) begin
            pc_out    <= pc_in;
            instr_out <= instr_in;
        end
        // If stall is high, outputs hold their current values
    end

endmodule