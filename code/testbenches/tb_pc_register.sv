//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:17:57
// Design Name: 
// Module Name: tb_pc_register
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

module tb_pc_register;

    logic        clk, rst, stall;
    logic [31:0] pc_next, pc;

    pc_register dut (
        .clk(clk), .rst(rst), .stall(stall),
        .pc_next(pc_next), .pc(pc)
    );

    // Generate Clock (10ns period -> 100 MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // 1. Initialize
        rst = 1; stall = 0; pc_next = 32'd0;
        @(negedge clk);

        // 2. Test Reset
        $display("Test 1: Reset");
        rst = 1; pc_next = 32'hFFFFFFFF; // Should be ignored while reset is high
        @(negedge clk);
        if (pc !== 32'd0) $fatal(1, "Reset failed: pc=%h", pc);
        
        // 3. Test Normal Increment
        $display("Test 2: Normal increment");
        rst = 0; pc_next = 32'd4; 
        @(negedge clk); // Wait for posedge to load 4
        if (pc !== 32'd4) $fatal(1, "Increment failed: pc=%h", pc);

        // 4. Test Stall
        $display("Test 3: Stall behavior");
        stall = 1; pc_next = 32'd8; 
        @(negedge clk); // Posedge happens, but stall is high, so PC should NOT change
        if (pc !== 32'd4) $fatal(1, "Stall failed: pc=%h, expected 4", pc);
        
        // 5. Release Stall, let it jump
        $display("Test 4: Release stall, branch to 0x00000010");
        stall = 0; pc_next = 32'h00000010;
        @(negedge clk);
        if (pc !== 32'h00000010) $fatal(1, "Jump failed: pc=%h", pc);

        $display("ALL PC REGISTER TESTS PASSED");
        $finish;
    end

endmodule