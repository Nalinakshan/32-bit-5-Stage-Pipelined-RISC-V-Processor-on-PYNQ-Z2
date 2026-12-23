//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:15:15
// Design Name: 
// Module Name: tb_regfile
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

module tb_regfile;

    logic        clk;
    logic        we;
    logic [4:0]  rs1, rs2, rd;
    logic [31:0] wd;
    logic [31:0] rd1, rd2;

    // Instantiate the Register File
    regfile dut (
        .clk(clk), .we(we),
        .rs1(rs1), .rs2(rs2), .rd(rd), .wd(wd),
        .rd1(rd1), .rd2(rd2)
    );

    // Generate Clock (10ns period -> 100 MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // 1. Initialize inputs
        we = 0; rs1 = 0; rs2 = 0; rd = 0; wd = 0;
        @(posedge clk); // Wait for the very first clock edge

        // 2. Test write to x1 and read back
        $display("Test 1: Write x1 = 0xAAAAAAAA");
        we = 1; rd = 5'd1; wd = 32'hAAAAAAAA;
        @(posedge clk); // Wait for next posedge. The DUT writes at the negedge in between.
        we = 0; 
        rs1 = 5'd1; rs2 = 5'd1; // Set read ports to x1
        #1; // Let combinational read settle
        if (rd1 !== 32'hAAAAAAAA || rd2 !== 32'hAAAAAAAA) 
            $fatal(1, "Test 1 failed: rd1=%h rd2=%h", rd1, rd2);

        // 3. Test write to x2 and read x1, x2 simultaneously
        $display("Test 2: Write x2 = 0x55555555, read x1 and x2");
        we = 1; rd = 5'd2; wd = 32'h55555555;
        @(posedge clk);
        we = 0;
        rs1 = 5'd1; rs2 = 5'd2;
        #1;
        if (rd1 !== 32'hAAAAAAAA || rd2 !== 32'h55555555) 
            $fatal(1, "Test 2 failed: rd1=%h rd2=%h", rd1, rd2);

        // 4. Test writing to x0 (must remain 0)
        $display("Test 3: Try to write x0 = 0xFFFFFFFF");
        we = 1; rd = 5'd0; wd = 32'hFFFFFFFF;
        @(posedge clk);
        we = 0;
        rs1 = 5'd0; rs2 = 5'd0;
        #1;
        if (rd1 !== 32'd0 || rd2 !== 32'd0) 
            $fatal(1, "Test 3 failed: x0 is not zero! rd1=%h rd2=%h", rd1, rd2);

        $display("ALL REGFILE TESTS PASSED");
        $finish;
    end

endmodule