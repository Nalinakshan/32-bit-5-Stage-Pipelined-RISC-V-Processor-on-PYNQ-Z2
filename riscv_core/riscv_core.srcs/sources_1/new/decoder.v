//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:27:30
// Design Name: 
// Module Name: decoder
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

module decoder (
    input  wire [31:0] instr,
    
    output wire [6:0]  opcode,
    output wire [4:0]  rd,
    output wire [2:0]  funct3,
    output wire [4:0]  rs1,
    output wire [4:0]  rs2,
    output wire [6:0]  funct7,
    output reg  [31:0] imm
);

    // 1. Fixed field extraction
    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign funct7 = instr[31:25];

    // 2. Immediate generation based on the opcode
    always @(*) begin
        case (opcode)
            // I-Type (addi, lw, jalr)
            7'b0010011, 7'b0000011, 7'b1100111: begin
                imm = {{20{instr[31]}}, instr[31:20]};
            end
            
            // S-Type (sw)
            7'b0100011: begin
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            end
            
            // B-Type (beq, bne, etc.)
            7'b1100011: begin
                imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
            end
            
            // U-Type (lui, auipc)
            7'b0110111, 7'b0010111: begin
                imm = {instr[31:12], 12'b0};
            end
            
            // J-Type (jal)
            7'b1101111: begin
                imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
            end
            
            // Default
            default: begin
                imm = 32'd0;
            end
        endcase
    end

endmodule