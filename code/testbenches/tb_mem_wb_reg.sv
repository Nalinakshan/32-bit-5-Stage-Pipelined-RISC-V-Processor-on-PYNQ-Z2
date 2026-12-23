//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 16:30:41
// Design Name: 
// Module Name: tb_mem_wb_reg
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

module tb_mem_wb_reg;

    logic        clk, rst;
    logic [31:0] alu_result_in, read_data_in;
    logic [4:0]  rd_in;
    logic        reg_write_in, mem_to_reg_in;
    
    logic [31:0] alu_result_out, read_data_out;
    logic [4:0]  rd_out;
    logic        reg_write_out, mem_to_reg_out;

    mem_wb_reg dut (
        .clk(clk), .rst(rst),
        .alu_result_in(alu_result_in), .read_data_in(read_data_in), .rd_in(rd_in),
        .reg_write_in(reg_write_in), .mem_to_reg_in(mem_to_reg_in),
        .alu_result_out(alu_result_out), .read_data_out(read_data_out), .rd_out(rd_out),
        .reg_write_out(reg_write_out), .mem_to_reg_out(mem_to_reg_out)
    );

    // Generate Clock
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Initialize
        rst = 1; alu_result_in = 0; read_data_in = 0; rd_in = 0;
        reg_write_in = 0; mem_to_reg_in = 0;
        @(negedge clk);

        // 1. Test R-Type passing through (ALU result)
        $display("Test 1: R-Type result");
        rst = 0; 
        alu_result_in = 32'h0000000F; // 15
        read_data_in = 32'h00000000;  // Not used
        rd_in = 5'd3;
        reg_write_in = 1; mem_to_reg_in = 0;
        @(negedge clk);
        if (alu_result_out !== 32'h0000000F || read_data_out !== 32'd0 || rd_out !== 5'd3 || mem_to_reg_out !== 0)
            $fatal(1, "R-Type load failed");

        // 2. Test Load instruction passing through (Memory data)
        $display("Test 2: Load result");
        alu_result_in = 32'h00000014; // Memory address (not used for writeback)
        read_data_in = 32'hABCDEF01;  // Actual data loaded from memory
        rd_in = 5'd5;
        reg_write_in = 1; mem_to_reg_in = 1; // Select memory data
        @(negedge clk);
        if (alu_result_out !== 32'h00000014 || read_data_out !== 32'hABCDEF01 || rd_out !== 5'd5 || mem_to_reg_out !== 1)
            $fatal(1, "Load failed");

        // 3. Test Reset
        $display("Test 3: Reset");
        rst = 1;
        @(negedge clk);
        if (alu_result_out !== 32'd0 || read_data_out !== 32'd0 || rd_out !== 5'd0 || reg_write_out !== 0)
            $fatal(1, "Reset failed");

        $display("ALL MEM/WB REG TESTS PASSED");
        $finish;
    end

endmodule
