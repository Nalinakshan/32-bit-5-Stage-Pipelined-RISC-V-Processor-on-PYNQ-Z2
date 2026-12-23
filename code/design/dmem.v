//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:33:23
// Design Name: 
// Module Name: dmem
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

module dmem (
    input  wire        clk,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] addr,
    input  wire [31:0] write_data,
    output wire [31:0] read_data
);

    // 64 words of 32-bit memory (256 bytes total)
    reg [31:0] mem [0:63];

    // Initialize to 0 for simulation
    integer i;
    initial begin
        for (i = 0; i < 64; i = i + 1) begin
            mem[i] = 32'd0;
        end
    end

    // Synchronous write (happens on clock edge)
    always @(posedge clk) begin
        if (mem_write) begin
            mem[addr[7:2]] <= write_data;
        end
    end

    // Asynchronous read (we will use mem_read in the testbench / top level to gate it if needed)
    assign read_data = mem_read ? mem[addr[7:2]] : 32'd0;

endmodule
