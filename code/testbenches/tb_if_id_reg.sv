//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:45:23
// Design Name: 
// Module Name: tb_if_id_reg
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

module tb_if_id_reg;

    logic        clk, rst, stall, flush;
    logic [31:0] pc_in, instr_in;
    logic [31:0] pc_out, instr_out;

    if_id_reg dut (
        .clk(clk), .rst(rst), .stall(stall), .flush(flush),
        .pc_in(pc_in), .instr_in(instr_in),
        .pc_out(pc_out), .instr_out(instr_out)
    );

    // Generate Clock
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Initialize
        rst = 1; stall = 0; flush = 0; pc_in = 0; instr_in = 0;
        @(negedge clk);

        // 1. Test Reset
        $display("Test 1: Reset");
        rst = 0; pc_in = 32'h00000004; instr_in = 32'h00500093; 
        @(negedge clk); // Wait for posedge to load
        if (pc_out !== 32'h00000004 || instr_out !== 32'h00500093) 
            $fatal(1, "Reset/Normal load failed");

        // 2. Test Stall
        $display("Test 2: Stall");
        stall = 1; pc_in = 32'h00000008; instr_in = 32'h00300113;
        @(negedge clk); // Posedge happens but stall is high
        if (pc_out !== 32'h00000004 || instr_out !== 32'h00500093) 
            $fatal(1, "Stall failed: values changed");

        // 3. Release Stall
        $display("Test 3: Release Stall");
        stall = 0; @(negedge clk);
        if (pc_out !== 32'h00000008 || instr_out !== 32'h00300113) 
            $fatal(1, "Release stall failed");

        // 4. Test Flush
        $display("Test 4: Flush");
        flush = 1; pc_in = 32'h0000000C; instr_in = 32'h002081b3;
        @(negedge clk);
        if (pc_out !== 32'd0 || instr_out !== 32'h00000013) 
            $fatal(1, "Flush failed");

        $display("ALL IF/ID REG TESTS PASSED");
        $finish;
    end

endmodule