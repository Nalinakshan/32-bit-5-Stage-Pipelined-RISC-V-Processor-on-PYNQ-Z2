//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:30:53
// Design Name: 
// Module Name: control_unit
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

module control_unit (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    
    output reg        reg_write,   // Write to register file
    output reg        mem_read,    // Read from data memory (Load)
    output reg        mem_write,   // Write to data memory (Store)
    output reg        mem_to_reg,  // 1: Write memory data to regfile, 0: Write ALU result
    output reg        alu_src,     // 0: Use rs2, 1: Use immediate
    output reg        branch,      // Is a branch instruction
    output reg        jump,        // Is a jump instruction
    output reg  [2:0] alu_op       // ALU operation code (matches our ALU)
);

    always @(*) begin
        // Default outputs (NOP)
        reg_write = 0; mem_read = 0; mem_write = 0; 
        mem_to_reg = 0; alu_src = 0; branch = 0; jump = 0;
        alu_op = 3'b000;

        case (opcode)
            // R-Type (add, sub, and, or, xor, sll, srl, slt)
            7'b0110011: begin
                reg_write = 1;
                alu_src = 0;
                case (funct3)
                    3'b000: alu_op = (funct7[5]) ? 3'b001 : 3'b000; // SUB or ADD
                    3'b111: alu_op = 3'b111; // SLT
                    3'b110: alu_op = 3'b011; // OR
                    3'b100: alu_op = 3'b100; // XOR
                    3'b010: alu_op = 3'b111; // SLT (unsigned ignored for now)
                    3'b001: alu_op = 3'b101; // SLL
                    3'b101: alu_op = 3'b110; // SRL
                    default: alu_op = 3'b000;
                endcase
            end

            // I-Type (addi, andi, ori, xori, slti)
            7'b0010011: begin
                reg_write = 1;
                alu_src = 1;
                case (funct3)
                    3'b000: alu_op = 3'b000; // ADDI
                    3'b111: alu_op = 3'b111; // SLTI
                    3'b110: alu_op = 3'b011; // ORI
                    3'b100: alu_op = 3'b100; // XORI
                    3'b001: alu_op = 3'b101; // SLLI
                    3'b101: alu_op = 3'b110; // SRLI
                    default: alu_op = 3'b000;
                endcase
            end

            // Load (lw)
            7'b0000011: begin
                reg_write = 1;
                mem_read = 1;
                mem_to_reg = 1;
                alu_src = 1;
                alu_op = 3'b000; // ADD (base + offset)
            end

            // Store (sw)
            7'b0100011: begin
                mem_write = 1;
                alu_src = 1;
                alu_op = 3'b000; // ADD (base + offset)
            end

            // Branch (beq, bne)
            7'b1100011: begin
                branch = 1;
                alu_src = 0;
                alu_op = 3'b001; // SUB (to compare rs1 and rs2)
            end

            // JAL
            7'b1101111: begin
                reg_write = 1;
                jump = 1;
            end

            // JALR
            7'b1100111: begin
                reg_write = 1;
                jump = 1;
                alu_src = 1;
                alu_op = 3'b000; // ADD
            end

            // LUI
            7'b0110111: begin
                reg_write = 1;
                alu_src = 1;
                alu_op = 3'b000;
            end

            default: ; // NOP
        endcase
    end

endmodule
