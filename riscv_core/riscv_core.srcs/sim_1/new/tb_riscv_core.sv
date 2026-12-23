`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 17:03:04
// Design Name: 
// Module Name: tb_riscv_core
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

module tb_riscv_core;

    logic        clk, rst;
    logic [31:0] pc_dbg, alu_dbg, wb_data_dbg;
    logic [4:0]  wb_rd_dbg;
    logic        wb_we_dbg;

    riscv_core #(.IMEM_FILE("top_imem.hex")) dut (
        .clk(clk), .rst(rst),
        .pc_debug(pc_dbg),
        .alu_result_debug(alu_dbg),
        .wb_data_debug(wb_data_dbg),
        .wb_rd_debug(wb_rd_dbg),
        .wb_reg_write_debug(wb_we_dbg)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Simple pass/fail counter
    integer errors;
    integer i;

    initial begin
        errors = 0;

        // Apply reset
        rst = 1;
        repeat(3) @(negedge clk);
        rst = 0;

        // Let the pipeline drain completely
        repeat(50) @(negedge clk);

        // ---------- Report actual register contents ----------
        $display("");
        $display("---- Register File Contents ----");
        for (i = 0; i < 10; i = i + 1)
            $display("  x%0d = %0d (0x%08h)", i, dut.rf.registers[i], dut.rf.registers[i]);
        $display("--------------------------------");
        $display("  mem[0] = %0d (0x%08h)", dut.dmem_inst.mem[0], dut.dmem_inst.mem[0]);
        $display("");

        // ---------- Check register file ----------
        if (dut.rf.registers[1] !== 32'd5)  begin
            $display("ERROR: x1 = %0d, expected 5", dut.rf.registers[1]); errors = errors + 1;
        end
        if (dut.rf.registers[2] !== 32'd3)  begin
            $display("ERROR: x2 = %0d, expected 3", dut.rf.registers[2]); errors = errors + 1;
        end
        if (dut.rf.registers[3] !== 32'd8)  begin
            $display("ERROR: x3 = %0d, expected 8", dut.rf.registers[3]); errors = errors + 1;
        end
        if (dut.rf.registers[4] !== 32'd3)  begin
            $display("ERROR: x4 = %0d, expected 3", dut.rf.registers[4]); errors = errors + 1;
        end
        if (dut.rf.registers[5] !== 32'd8)  begin
            $display("ERROR: x5 = %0d, expected 8", dut.rf.registers[5]); errors = errors + 1;
        end
        if (dut.rf.registers[6] !== 32'd13) begin
            $display("ERROR: x6 = %0d, expected 13", dut.rf.registers[6]); errors = errors + 1;
        end

        // ---------- Check data memory ----------
        if (dut.dmem_inst.mem[0] !== 32'd8) begin
            $display("ERROR: mem[0] = %0d, expected 8", dut.dmem_inst.mem[0]); errors = errors + 1;
        end

        // ---------- Final verdict ----------
        if (errors == 0) begin
            $display("===================================");
            $display("   RISCV CORE INTEGRATION PASSED   ");
            $display("===================================");
        end else begin
            $display("===================================");
            $display("   RISCV CORE INTEGRATION FAILED   ");
            $display("   %0d error(s) detected            ", errors);
            $display("===================================");
            $fatal(1, "Integration test failed");
        end

        $finish;
    end

endmodule