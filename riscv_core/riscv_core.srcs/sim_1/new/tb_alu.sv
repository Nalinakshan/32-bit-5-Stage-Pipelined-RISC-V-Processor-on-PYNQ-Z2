//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:09:26
// Design Name: 
// Module Name: tb_alu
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

module tb_alu;

    logic [31:0] a, b;
    logic [2:0]  alu_op;
    logic [31:0] result;
    logic        zero;

    alu dut (
        .a(a), .b(b), .alu_op(alu_op),
        .result(result), .zero(zero)
    );

    initial begin
        // ADD
        a = 32'd10; b = 32'd5; alu_op = 3'b000; #10;
        if (result !== 32'd15) $fatal(1, "ADD failed: got %0d expected 15", result);

        // SUB
        a = 32'd10; b = 32'd5; alu_op = 3'b001; #10;
        if (result !== 32'd5)  $fatal(1, "SUB failed: got %0d expected 5", result);

        // AND
        a = 32'hFFFF_0000; b = 32'h0F0F_0F0F; alu_op = 3'b010; #10;
        if (result !== 32'h0F0F_0000) $fatal(1, "AND failed");

        // OR
        a = 32'hFFFF_0000; b = 32'h0F0F_0F0F; alu_op = 3'b011; #10;
        if (result !== 32'hFFFF_0F0F) $fatal(1, "OR failed");

        // XOR
        a = 32'hFFFF_FFFF; b = 32'h0000_FFFF; alu_op = 3'b100; #10;
        if (result !== 32'hFFFF_0000) $fatal(1, "XOR failed");

        // SLL
        a = 32'd1; b = 32'd4; alu_op = 3'b101; #10;
        if (result !== 32'd16) $fatal(1, "SLL failed");

        // SRL
        a = 32'h8000_0000; b = 32'd4; alu_op = 3'b110; #10;
        if (result !== 32'h0800_0000) $fatal(1, "SRL failed");

        // SLT signed: -1 < 1 => 1
        a = 32'hFFFF_FFFF; b = 32'd1; alu_op = 3'b111; #10;
        if (result !== 32'd1) $fatal(1, "SLT failed");

        // zero flag
        a = 32'd7; b = 32'd7; alu_op = 3'b001; #10;
        if (zero !== 1'b1) $fatal(1, "zero flag failed");

        $display("ALL ALU TESTS PASSED");
        $finish;
    end

endmodule
