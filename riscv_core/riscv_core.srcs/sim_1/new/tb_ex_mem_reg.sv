//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 16:28:14
// Design Name: 
// Module Name: tb_ex_mem_reg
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

module tb_ex_mem_reg;

    logic        clk, rst;
    logic [31:0] alu_result_in, rs2_data_in;
    logic [4:0]  rd_in;
    logic        reg_write_in, mem_read_in, mem_write_in, mem_to_reg_in;
    
    logic [31:0] alu_result_out, rs2_data_out;
    logic [4:0]  rd_out;
    logic        reg_write_out, mem_read_out, mem_write_out, mem_to_reg_out;

    ex_mem_reg dut (
        .clk(clk), .rst(rst),
        .alu_result_in(alu_result_in), .rs2_data_in(rs2_data_in), .rd_in(rd_in),
        .reg_write_in(reg_write_in), .mem_read_in(mem_read_in), .mem_write_in(mem_write_in), .mem_to_reg_in(mem_to_reg_in),
        .alu_result_out(alu_result_out), .rs2_data_out(rs2_data_out), .rd_out(rd_out),
        .reg_write_out(reg_write_out), .mem_read_out(mem_read_out), .mem_write_out(mem_write_out), .mem_to_reg_out(mem_to_reg_out)
    );

    // Generate Clock
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Initialize
        rst = 1; alu_result_in = 0; rs2_data_in = 0; rd_in = 0;
        reg_write_in = 0; mem_read_in = 0; mem_write_in = 0; mem_to_reg_in = 0;
        @(negedge clk);

        // 1. Test Normal Load (Store Instruction - sw)
        $display("Test 1: Normal Load (Store instruction)");
        rst = 0; 
        alu_result_in = 32'h00000010; // Memory address
        rs2_data_in = 32'hDEADBEEF;   // Data to store
        rd_in = 5'd0;                 // No destination for stores
        reg_write_in = 0; mem_read_in = 0; mem_write_in = 1; mem_to_reg_in = 0;
        @(negedge clk);
        if (alu_result_out !== 32'h00000010 || rs2_data_out !== 32'hDEADBEEF || mem_write_out !== 1)
            $fatal(1, "Normal Load failed");

        // 2. Test Normal Load (Load Instruction - lw)
        $display("Test 2: Normal Load (Load instruction)");
        alu_result_in = 32'h00000014; // Memory address
        rs2_data_in = 32'h00000000;   // Not used
        rd_in = 5'd5;                 // Destination register
        reg_write_in = 1; mem_read_in = 1; mem_write_in = 0; mem_to_reg_in = 1;
        @(negedge clk);
        if (alu_result_out !== 32'h00000014 || rd_out !== 5'd5 || mem_read_out !== 1 || mem_to_reg_out !== 1)
            $fatal(1, "Load failed");

        // 3. Test Reset
        $display("Test 3: Reset");
        rst = 1;
        @(negedge clk);
        if (alu_result_out !== 32'd0 || rd_out !== 5'd0 || mem_read_out !== 0)
            $fatal(1, "Reset failed");

        $display("ALL EX/MEM REG TESTS PASSED");
        $finish;
    end

endmodule