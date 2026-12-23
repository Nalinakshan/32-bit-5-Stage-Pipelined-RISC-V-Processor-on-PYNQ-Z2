//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:23:29
// Design Name: 
// Module Name: imem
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

module imem #(
    parameter INIT_FILE = "imem.hex"
) (
    input  wire [31:0] addr,
    output wire [31:0] instr
);

    reg [31:0] mem [0:63];

    initial begin
        // Hardcoded program for hardware debug
        mem[0] = 32'h00500093; // addi x1, x0, 5
        mem[1] = 32'h00300113; // addi x2, x0, 3
        mem[2] = 32'h002081b3; // add x3, x1, x2
        mem[3] = 32'h40118233; // sub x4, x3, x1
        mem[4] = 32'h00302023; // sw x3, 0(x0)
        mem[5] = 32'h00002283; // lw x5, 0(x0)
        mem[6] = 32'h00128333; // add x6, x5, x1
        
        // Fill the rest with NOPs
        mem[7]  = 32'h00000013;
        mem[8]  = 32'h00000013;
        mem[9]  = 32'h00000013;
        
        // Optional: uncomment the line below to still use the hex file
        // $readmemh(INIT_FILE, mem);
    end

    assign instr = mem[addr[7:2]];

endmodule