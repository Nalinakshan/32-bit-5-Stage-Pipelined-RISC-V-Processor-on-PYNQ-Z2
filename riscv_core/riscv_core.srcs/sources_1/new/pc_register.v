//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:17:16
// Design Name: 
// Module Name: pc_register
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

module pc_register (
    input  wire        clk,
    input  wire        rst,       // Active-high reset
    input  wire        stall,     // Freeze PC if high
    input  wire [31:0] pc_next,   // Next PC value
    output reg  [31:0] pc         // Current PC value
);

    always @(posedge clk) begin
        if (rst) begin
            pc <= 32'd0;
        end else if (!stall) begin
            pc <= pc_next;
        end
        // If stall is high, pc simply holds its current value (implicit)
    end

endmodule