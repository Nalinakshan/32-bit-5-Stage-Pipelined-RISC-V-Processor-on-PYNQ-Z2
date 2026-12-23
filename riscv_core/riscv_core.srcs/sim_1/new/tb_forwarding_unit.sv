//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:37:45
// Design Name: 
// Module Name: tb_forwarding_unit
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

module tb_forwarding_unit;

    logic [4:0] ex_rs1, ex_rs2, mem_rd, wb_rd;
    logic       mem_reg_write, wb_reg_write;
    logic [1:0] forward_a, forward_b;

    forwarding_unit dut (
        .ex_rs1(ex_rs1), .ex_rs2(ex_rs2),
        .mem_rd(mem_rd), .mem_reg_write(mem_reg_write),
        .wb_rd(wb_rd), .wb_reg_write(wb_reg_write),
        .forward_a(forward_a), .forward_b(forward_b)
    );

    initial begin
        // Initialize
        ex_rs1 = 0; ex_rs2 = 0; mem_rd = 0; wb_rd = 0;
        mem_reg_write = 0; wb_reg_write = 0;

        // 1. No hazards
        $display("Test 1: No forwarding needed");
        ex_rs1 = 5'd1; ex_rs2 = 5'd2; #1;
        if (forward_a !== 2'b00 || forward_b !== 2'b00) $fatal(1, "Test 1 failed");

        // 2. EX/MEM hazard on rs1
        $display("Test 2: EX/MEM hazard (Forward A)");
        mem_reg_write = 1; mem_rd = 5'd1; wb_reg_write = 0; #1;
        if (forward_a !== 2'b10 || forward_b !== 2'b00) $fatal(1, "Test 2 failed");

        // 3. EX/MEM hazard on rs2
        $display("Test 3: EX/MEM hazard (Forward B)");
        mem_rd = 5'd2; #1;
        if (forward_a !== 2'b00 || forward_b !== 2'b10) $fatal(1, "Test 3 failed");

        // 4. MEM/WB hazard (assuming no EX/MEM hazard)
        $display("Test 4: MEM/WB hazard");
        mem_reg_write = 0; wb_reg_write = 1; wb_rd = 5'd1; #1;
        if (forward_a !== 2'b01 || forward_b !== 2'b00) $fatal(1, "Test 4 failed");

        // 5. Priority: EX/MEM should override MEM/WB
        $display("Test 5: EX/MEM overrides MEM/WB");
        mem_reg_write = 1; mem_rd = 5'd1; wb_reg_write = 1; wb_rd = 5'd1; #1;
        if (forward_a !== 2'b10) $fatal(1, "Test 5 failed: Priority error");

        // 6. Do not forward x0
        $display("Test 6: No forwarding for x0");
        mem_reg_write = 1; mem_rd = 5'd0; wb_reg_write = 1; wb_rd = 5'd0; ex_rs1 = 5'd0; ex_rs2 = 5'd0; #1;
        if (forward_a !== 2'b00 || forward_b !== 2'b00) $fatal(1, "Test 6 failed: Forwared x0!");

        $display("ALL FORWARDING UNIT TESTS PASSED");
        $finish;
    end

endmodule
