//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:24:50
// Design Name: 
// Module Name: tb_imem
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

module tb_imem;

    logic [31:0] addr;
    logic [31:0] instr;

    imem dut (
        .addr(addr),
        .instr(instr)
    );

    initial begin
        // Test Address 0
        $display("Test 1: Read address 0");
        addr = 32'd0; #5;
        if (instr !== 32'h00500093) $fatal(1, "Addr 0 failed: got %h", instr);

        // Test Address 4
        $display("Test 2: Read address 4");
        addr = 32'd4; #5;
        if (instr !== 32'h00300113) $fatal(1, "Addr 4 failed: got %h", instr);

        // Test Address 8
        $display("Test 3: Read address 8");
        addr = 32'd8; #5;
        if (instr !== 32'h002081b3) $fatal(1, "Addr 8 failed: got %h", instr);

        // Test unaligned address (e.g., 2 should read the same as 0 due to word alignment)
        $display("Test 4: Unaligned address (2)");
        addr = 32'd2; #5;
        if (instr !== 32'h00500093) $fatal(1, "Addr 2 failed: got %h", instr);

        $display("ALL IMEM TESTS PASSED");
        $finish;
    end

endmodule