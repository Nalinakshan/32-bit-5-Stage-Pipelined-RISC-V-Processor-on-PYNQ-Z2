//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:40:42
// Design Name: 
// Module Name: tb_hazard_unit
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

module tb_hazard_unit;

    logic       id_ex_mem_read;
    logic [4:0] id_ex_rd;
    logic [4:0] if_id_rs1, if_id_rs2;
    logic       stall_if, stall_id, flush_ex;

    hazard_unit dut (
        .id_ex_mem_read(id_ex_mem_read), .id_ex_rd(id_ex_rd),
        .if_id_rs1(if_id_rs1), .if_id_rs2(if_id_rs2),
        .stall_if(stall_if), .stall_id(stall_id), .flush_ex(flush_ex)
    );

    initial begin
        // Initialize
        id_ex_mem_read = 0; id_ex_rd = 0; if_id_rs1 = 0; if_id_rs2 = 0;

        // 1. No Load, no hazard
        $display("Test 1: No load in EX");
        id_ex_mem_read = 0; id_ex_rd = 5'd1; if_id_rs1 = 5'd1; if_id_rs2 = 5'd2; #1;
        if (stall_if !== 0 || flush_ex !== 0) $fatal(1, "Test 1 failed");

        // 2. Load in EX, but destination doesn't match sources
        $display("Test 2: Load in EX, no match");
        id_ex_mem_read = 1; id_ex_rd = 5'd1; if_id_rs1 = 5'd2; if_id_rs2 = 5'd3; #1;
        if (stall_if !== 0 || flush_ex !== 0) $fatal(1, "Test 2 failed");

        // 3. Load-use hazard on rs1
        $display("Test 3: Load-use hazard on rs1");
        id_ex_mem_read = 1; id_ex_rd = 5'd1; if_id_rs1 = 5'd1; if_id_rs2 = 5'd3; #1;
        if (stall_if !== 1 || stall_id !== 1 || flush_ex !== 1) $fatal(1, "Test 3 failed");

        // 4. Load-use hazard on rs2
        $display("Test 4: Load-use hazard on rs2");
        id_ex_mem_read = 1; id_ex_rd = 5'd1; if_id_rs1 = 5'd3; if_id_rs2 = 5'd1; #1;
        if (stall_if !== 1 || stall_id !== 1 || flush_ex !== 1) $fatal(1, "Test 4 failed");

        // 5. Load to x0 (should not stall)
        $display("Test 5: Load to x0, no stall");
        id_ex_mem_read = 1; id_ex_rd = 5'd0; if_id_rs1 = 5'd0; if_id_rs2 = 5'd0; #1;
        if (stall_if !== 0 || flush_ex !== 0) $fatal(1, "Test 5 failed");

        $display("ALL HAZARD UNIT TESTS PASSED");
        $finish;
    end

endmodule
