//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:08:04
// Design Name: 
// Module Name: alu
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

module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  alu_op,
    output reg  [31:0] result,
    output wire        zero
);

    assign zero = (result == 32'd0);

    always @(*) begin
        case (alu_op)
            3'b000: result = a + b;                                     // ADD
            3'b001: result = a - b;                                     // SUB
            3'b010: result = a & b;                                     // AND
            3'b011: result = a | b;                                     // OR
            3'b100: result = a ^ b;                                     // XOR
            3'b101: result = a << b[4:0];                               // SLL
            3'b110: result = a >> b[4:0];                               // SRL
            3'b111: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT (signed)
            default: result = 32'd0;
        endcase
    end

endmodule