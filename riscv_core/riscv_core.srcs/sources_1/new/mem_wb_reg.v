//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 16:29:55
// Design Name: 
// Module Name: mem_wb_reg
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

module mem_wb_reg (
    input  wire        clk,
    input  wire        rst,
    
    // Data from MEM Stage
    input  wire [31:0] alu_result_in,
    input  wire [31:0] read_data_in,
    input  wire [4:0]  rd_in,
    
    // Control from MEM Stage
    input  wire        reg_write_in,
    input  wire        mem_to_reg_in,
    
    // Data to WB Stage
    output reg  [31:0] alu_result_out,
    output reg  [31:0] read_data_out,
    output reg  [4:0]  rd_out,
    
    // Control to WB Stage
    output reg         reg_write_out,
    output reg         mem_to_reg_out
);

    always @(posedge clk) begin
        if (rst) begin
            alu_result_out <= 32'd0;
            read_data_out  <= 32'd0;
            rd_out         <= 5'd0;
            reg_write_out  <= 1'b0;
            mem_to_reg_out <= 1'b0;
        end 
        else begin
            alu_result_out <= alu_result_in;
            read_data_out  <= read_data_in;
            rd_out         <= rd_in;
            reg_write_out  <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
        end
    end

endmodule