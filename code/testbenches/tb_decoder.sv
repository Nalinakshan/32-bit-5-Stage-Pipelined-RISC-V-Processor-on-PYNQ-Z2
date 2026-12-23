//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:28:12
// Design Name: 
// Module Name: tb_decoder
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

module tb_decoder;

    logic [31:0] instr;
    logic [6:0]  opcode, funct7;
    logic [4:0]  rd, rs1, rs2;
    logic [2:0]  funct3;
    logic [31:0] imm;

    decoder dut (
        .instr(instr), .opcode(opcode), .rd(rd),
        .funct3(funct3), .rs1(rs1), .rs2(rs2),
        .funct7(funct7), .imm(imm)
    );

    initial begin
        // 1. I-Type: addi x1, x0, -1  (0xFFF00093)
        // Opcode: 0010011, rd: 1, rs1: 0, imm: -1
        $display("Test 1: I-Type (addi x1, x0, -1)");
        instr = 32'hFFF00093; #5;
        if (opcode !== 7'b0010011 || rd !== 5'd1 || rs1 !== 5'd0 || imm !== 32'hFFFFFFFF)
            $fatal(1, "I-Type failed");

        // 2. S-Type: sw x1, 4(x0)  (0x00102223)
        // Opcode: 0100011, rs1: 0, rs2: 1, imm: 4
        $display("Test 2: S-Type (sw x1, 4(x0))");
        instr = 32'h00102223; #5;
        if (opcode !== 7'b0100011 || rs1 !== 5'd0 || rs2 !== 5'd1 || imm !== 32'd4)
            $fatal(1, "S-Type failed");

        // 3. B-Type: beq x1, x2, 8  (0x00208463)
        // Opcode: 1100011, rs1: 1, rs2: 2, funct3: 000, imm: 8
        $display("Test 3: B-Type (beq x1, x2, 8)");
        instr = 32'h00208463; #5;
        if (opcode !== 7'b1100011 || rs1 !== 5'd1 || rs2 !== 5'd2 || funct3 !== 3'b000 || imm !== 32'd8)
            $fatal(1, "B-Type failed");

        // 4. U-Type: lui x1, 0x12345  (0x123450B7)
        // Opcode: 0110111, rd: 1, imm: 0x12345000
        $display("Test 4: U-Type (lui x1, 0x12345)");
        instr = 32'h123450B7; #5;
        if (opcode !== 7'b0110111 || rd !== 5'd1 || imm !== 32'h12345000)
            $fatal(1, "U-Type failed");

        // 5. J-Type: jal x0, 8  (0x0080006F)
        // Opcode: 1101111, rd: 0, imm: 8
        $display("Test 5: J-Type (jal x0, 8)");
        instr = 32'h0080006F; #5;
        if (opcode !== 7'b1101111 || rd !== 5'd0 || imm !== 32'd8)
            $fatal(1, "J-Type failed");

        $display("ALL DECODER TESTS PASSED");
        $finish;
    end

endmodule