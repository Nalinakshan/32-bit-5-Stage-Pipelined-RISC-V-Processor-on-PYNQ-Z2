//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:14:21
// Design Name: 
// Module Name: regfile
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

module regfile (
    input  wire        clk,
    input  wire        we,       // write enable
    input  wire [4:0]  rs1,      // read address 1
    input  wire [4:0]  rs2,      // read address 2
    input  wire [4:0]  rd,       // write address
    input  wire [31:0] wd,       // write data
    output wire [31:0] rd1,      // read data 1
    output wire [31:0] rd2       // read data 2
);

    reg [31:0] registers [0:31];
    
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            registers[i] = 32'd0;
        end
    end

    always @(negedge clk) begin
        if (we && (rd != 5'd0)) begin
            registers[rd] <= wd;
        end
    end

    assign rd1 = (rs1 == 5'd0) ? 32'd0 : registers[rs1];
    assign rd2 = (rs2 == 5'd0) ? 32'd0 : registers[rs2];

endmodule