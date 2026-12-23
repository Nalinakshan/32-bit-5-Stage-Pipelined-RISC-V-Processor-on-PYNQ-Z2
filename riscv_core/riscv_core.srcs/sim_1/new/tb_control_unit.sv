//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:31:37
// Design Name: 
// Module Name: tb_control_unit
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

module tb_control_unit;

    logic [6:0] opcode, funct7;
    logic [2:0] funct3;
    logic       reg_write, mem_read, mem_write, mem_to_reg, alu_src, branch, jump;
    logic [2:0] alu_op;

    control_unit dut (
        .opcode(opcode), .funct3(funct3), .funct7(funct7),
        .reg_write(reg_write), .mem_read(mem_read), .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .alu_src(alu_src), .branch(branch),
        .jump(jump), .alu_op(alu_op)
    );

    initial begin
        // 1. R-Type: add x3, x1, x2 (opcode=0110011, funct3=000, funct7=0000000)
        $display("Test 1: R-Type (add)");
        opcode = 7'b0110011; funct3 = 3'b000; funct7 = 7'b0000000; #5;
        if (reg_write !== 1 || alu_src !== 0 || alu_op !== 3'b000)
            $fatal(1, "R-Type ADD failed");

        // 2. R-Type: sub x3, x1, x2 (funct7=0100000)
        $display("Test 2: R-Type (sub)");
        opcode = 7'b0110011; funct3 = 3'b000; funct7 = 7'b0100000; #5;
        if (reg_write !== 1 || alu_src !== 0 || alu_op !== 3'b001)
            $fatal(1, "R-Type SUB failed");

        // 3. I-Type: addi x1, x0, 5 (opcode=0010011, funct3=000)
        $display("Test 3: I-Type (addi)");
        opcode = 7'b0010011; funct3 = 3'b000; #5;
        if (reg_write !== 1 || alu_src !== 1 || alu_op !== 3'b000)
            $fatal(1, "I-Type ADDI failed");

        // 4. Load: lw x1, 0(x2) (opcode=0000011)
        $display("Test 4: Load (lw)");
        opcode = 7'b0000011; funct3 = 3'b010; #5;
        if (reg_write !== 1 || mem_read !== 1 || mem_to_reg !== 1 || alu_src !== 1)
            $fatal(1, "Load failed");

        // 5. Store: sw x1, 0(x2) (opcode=0100011)
        $display("Test 5: Store (sw)");
        opcode = 7'b0100011; funct3 = 3'b010; #5;
        if (mem_write !== 1 || alu_src !== 1 || reg_write !== 0)
            $fatal(1, "Store failed");

        // 6. Branch: beq x1, x2, 8 (opcode=1100011)
        $display("Test 6: Branch (beq)");
        opcode = 7'b1100011; funct3 = 3'b000; #5;
        if (branch !== 1 || alu_op !== 3'b001)
            $fatal(1, "Branch failed");

        // 7. JAL: jal x1, 8 (opcode=1101111)
        $display("Test 7: JAL");
        opcode = 7'b1101111; #5;
        if (jump !== 1 || reg_write !== 1)
            $fatal(1, "JAL failed");

        $display("ALL CONTROL UNIT TESTS PASSED");
        $finish;
    end

endmodule
