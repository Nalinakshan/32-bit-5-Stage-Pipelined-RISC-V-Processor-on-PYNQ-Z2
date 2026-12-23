//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:46:54
// Design Name: 
// Module Name: id_ex_reg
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

module id_ex_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        flush,       // Insert bubble (e.g., from load-use hazard)
    
    // Data from ID Stage
    input  wire [31:0] pc_in,
    input  wire [31:0] rs1_data_in,
    input  wire [31:0] rs2_data_in,
    input  wire [31:0] imm_in,
    input  wire [4:0]  rs1_in,
    input  wire [4:0]  rs2_in,
    input  wire [4:0]  rd_in,
    
    // Control from ID Stage
    input  wire        reg_write_in,
    input  wire        mem_read_in,
    input  wire        mem_write_in,
    input  wire        mem_to_reg_in,
    input  wire        alu_src_in,
    input  wire [2:0]  alu_op_in,
    input  wire        branch_in,
    input  wire        jump_in,
    
    // Data to EX Stage
    output reg  [31:0] pc_out,
    output reg  [31:0] rs1_data_out,
    output reg  [31:0] rs2_data_out,
    output reg  [31:0] imm_out,
    output reg  [4:0]  rs1_out,
    output reg  [4:0]  rs2_out,
    output reg  [4:0]  rd_out,
    
    // Control to EX Stage
    output reg         reg_write_out,
    output reg         mem_read_out,
    output reg         mem_write_out,
    output reg         mem_to_reg_out,
    output reg         alu_src_out,
    output reg  [2:0]  alu_op_out,
    output reg         branch_out,
    output reg         jump_out
);

    always @(posedge clk) begin
        if (rst || flush) begin
            // Zero out data
            pc_out        <= 32'd0;
            rs1_data_out  <= 32'd0;
            rs2_data_out  <= 32'd0;
            imm_out       <= 32'd0;
            rs1_out       <= 5'd0;
            rs2_out       <= 5'd0;
            rd_out        <= 5'd0;
            
            // Zero out all control signals (This acts as a NOP)
            reg_write_out <= 1'b0;
            mem_read_out  <= 1'b0;
            mem_write_out <= 1'b0;
            mem_to_reg_out<= 1'b0;
            alu_src_out   <= 1'b0;
            alu_op_out    <= 3'b000;
            branch_out    <= 1'b0;
            jump_out      <= 1'b0;
        end 
        else begin
            // Data
            pc_out        <= pc_in;
            rs1_data_out  <= rs1_data_in;
            rs2_data_out  <= rs2_data_in;
            imm_out       <= imm_in;
            rs1_out       <= rs1_in;
            rs2_out       <= rs2_in;
            rd_out        <= rd_in;
            
            // Control
            reg_write_out <= reg_write_in;
            mem_read_out  <= mem_read_in;
            mem_write_out <= mem_write_in;
            mem_to_reg_out<= mem_to_reg_in;
            alu_src_out   <= alu_src_in;
            alu_op_out    <= alu_op_in;
            branch_out    <= branch_in;
            jump_out      <= jump_in;
        end
    end

endmodule
