//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 16:25:19
// Design Name: 
// Module Name: tb_id_ex_reg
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

module tb_id_ex_reg;

    logic        clk, rst, flush;
    logic [31:0] pc_in, rs1_data_in, rs2_data_in, imm_in;
    logic [4:0]  rs1_in, rs2_in, rd_in;
    logic        reg_write_in, mem_read_in, mem_write_in, mem_to_reg_in, alu_src_in, branch_in, jump_in;
    logic [2:0]  alu_op_in;
    
    logic [31:0] pc_out, rs1_data_out, rs2_data_out, imm_out;
    logic [4:0]  rs1_out, rs2_out, rd_out;
    logic        reg_write_out, mem_read_out, mem_write_out, mem_to_reg_out, alu_src_out, branch_out, jump_out;
    logic [2:0]  alu_op_out;

    id_ex_reg dut (
        .clk(clk), .rst(rst), .flush(flush),
        .pc_in(pc_in), .rs1_data_in(rs1_data_in), .rs2_data_in(rs2_data_in), .imm_in(imm_in),
        .rs1_in(rs1_in), .rs2_in(rs2_in), .rd_in(rd_in),
        .reg_write_in(reg_write_in), .mem_read_in(mem_read_in), .mem_write_in(mem_write_in),
        .mem_to_reg_in(mem_to_reg_in), .alu_src_in(alu_src_in), .alu_op_in(alu_op_in), 
        .branch_in(branch_in), .jump_in(jump_in),
        .pc_out(pc_out), .rs1_data_out(rs1_data_out), .rs2_data_out(rs2_data_out), .imm_out(imm_out),
        .rs1_out(rs1_out), .rs2_out(rs2_out), .rd_out(rd_out),
        .reg_write_out(reg_write_out), .mem_read_out(mem_read_out), .mem_write_out(mem_write_out),
        .mem_to_reg_out(mem_to_reg_out), .alu_src_out(alu_src_out), .alu_op_out(alu_op_out), 
        .branch_out(branch_out), .jump_out(jump_out)
    );

    // Generate Clock
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Initialize
        rst = 1; flush = 0;
        pc_in = 0; rs1_data_in = 0; rs2_data_in = 0; imm_in = 0;
        rs1_in = 0; rs2_in = 0; rd_in = 0;
        reg_write_in = 0; mem_read_in = 0; mem_write_in = 0; mem_to_reg_in = 0; 
        alu_src_in = 0; alu_op_in = 0; branch_in = 0; jump_in = 0;
        @(negedge clk);

        // 1. Test Normal Load (R-Type instruction)
        $display("Test 1: Normal Load");
        rst = 0; 
        pc_in = 32'h00000004; rs1_data_in = 32'd10; rs2_data_in = 32'd5; imm_in = 32'd0;
        rs1_in = 5'd1; rs2_in = 5'd2; rd_in = 5'd3;
        reg_write_in = 1; alu_op_in = 3'b000; // ADD
        @(negedge clk); // Wait for posedge
        if (pc_out !== 32'h00000004 || rs1_data_out !== 32'd10 || reg_write_out !== 1 || alu_op_out !== 3'b000)
            $fatal(1, "Normal Load failed");

        // 2. Test Flush (Insert Bubble)
        $display("Test 2: Flush (Bubble)");
        flush = 1;
        // Feed in new random data that should be ignored
        pc_in = 32'h00000008; rs1_data_in = 32'd99; rs2_data_in = 32'd88; rd_in = 5'd4;
        reg_write_in = 1; alu_op_in = 3'b010;
        @(negedge clk); // Wait for posedge
        // Everything should be zeroed out
        if (pc_out !== 32'd0 || rs1_data_out !== 32'd0 || reg_write_out !== 0 || alu_op_out !== 3'b000)
            $fatal(1, "Flush failed: signals not zeroed!");

        // 3. Test Recovery after Flush
        $display("Test 3: Recovery after Flush");
        flush = 0;
        pc_in = 32'h0000000C; rs1_data_in = 32'd42; rs2_data_in = 32'd24; rd_in = 5'd5;
        reg_write_in = 1; alu_op_in = 3'b001; // SUB
        @(negedge clk);
        if (pc_out !== 32'h0000000C || rs1_data_out !== 32'd42 || reg_write_out !== 1 || alu_op_out !== 3'b001)
            $fatal(1, "Recovery failed");

        $display("ALL ID/EX REG TESTS PASSED");
        $finish;
    end

endmodule