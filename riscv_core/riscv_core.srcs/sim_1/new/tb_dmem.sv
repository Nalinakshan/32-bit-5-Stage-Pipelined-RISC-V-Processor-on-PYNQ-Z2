//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:34:06
// Design Name: 
// Module Name: tb_dmem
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

module tb_dmem;

    logic        clk;
    logic        mem_read, mem_write;
    logic [31:0] addr, write_data, read_data;

    dmem dut (
        .clk(clk), .mem_read(mem_read), .mem_write(mem_write),
        .addr(addr), .write_data(write_data), .read_data(read_data)
    );

    // Generate Clock (10ns period -> 100 MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // 1. Initialize
        mem_read = 0; mem_write = 0; addr = 0; write_data = 0;
        @(negedge clk);

        // 2. Test Write
        $display("Test 1: Write 0xDEADBEEF to address 4");
        mem_write = 1; addr = 32'd4; write_data = 32'hDEADBEEF;
        @(negedge clk); // Wait for posedge to do the write
        mem_write = 0;

        // 3. Test Read
        $display("Test 2: Read from address 4");
        mem_read = 1; addr = 32'd4;
        #1; // Let combinational read settle
        if (read_data !== 32'hDEADBEEF) 
            $fatal(1, "Read failed: got %h", read_data);

        // 4. Test Write to a different address
        $display("Test 3: Write 0x12345678 to address 8");
        mem_write = 1; addr = 32'd8; write_data = 32'h12345678;
        @(negedge clk);
        mem_write = 0;

        // 5. Read both to verify they didn't overwrite each other
        $display("Test 4: Read address 4 and 8");
        addr = 32'd4; #1;
        if (read_data !== 32'hDEADBEEF) $fatal(1, "Addr 4 corrupted");
        addr = 32'd8; #1;
        if (read_data !== 32'h12345678) $fatal(1, "Addr 8 corrupted");

        // 6. Test MemRead = 0 (should output 0)
        $display("Test 5: Ensure mem_read=0 outputs 0");
        mem_read = 0; addr = 32'd4; #1;
        if (read_data !== 32'd0) $fatal(1, "Read gating failed");

        $display("ALL DMEM TESTS PASSED");
        $finish;
    end

endmodule