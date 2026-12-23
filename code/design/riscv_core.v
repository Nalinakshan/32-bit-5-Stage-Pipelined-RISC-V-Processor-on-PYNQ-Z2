//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 17:02:18
// Design Name: 
// Module Name: riscv_core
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

module riscv_core #(
    parameter IMEM_FILE = "imem.hex"
) (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] pc_debug,
    output wire [31:0] alu_result_debug,
    output wire [31:0] wb_data_debug,
    output wire [4:0]  wb_rd_debug,
    output wire        wb_reg_write_debug,
    output wire [31:0] x6_debug           // <--- ADDED for hardware LED
);

    // =====================================================
    // Signals between EX/MEM and WB (used by forwarding)
    // =====================================================
    wire [31:0] alu_result_exmem, rs2_data_exmem;
    wire [4:0]  rd_exmem;
    wire        reg_write_exmem, mem_read_exmem, mem_write_exmem, mem_to_reg_exmem;

    wire [31:0] alu_result_wb, read_data_wb;
    wire [4:0]  rd_wb;
    wire        reg_write_wb, mem_to_reg_wb;

    wire [31:0] wb_data;
    wire [4:0]  wb_rd;
    wire        wb_reg_write;

    // =====================================================
    // Control signals shared between stages
    // =====================================================
    wire stall_if, stall_id;
    wire hazard_flush_ex;
    wire branch_taken;
    wire flush_ex    = hazard_flush_ex || branch_taken;
    wire flush_if_id = branch_taken;

    // =====================================================
    // IF STAGE
    // =====================================================
    wire [31:0] pc_current, pc_next;
    wire [31:0] instr_if;

    pc_register pc_reg (
        .clk(clk), .rst(rst),
        .stall(stall_if && !branch_taken),
        .pc_next(pc_next),
        .pc(pc_current)
    );

    imem #(.INIT_FILE(IMEM_FILE)) imem_inst (
        .addr(pc_current),
        .instr(instr_if)
    );

    wire [31:0] pc_id, instr_id;

    if_id_reg if_id (
        .clk(clk), .rst(rst),
        .stall(stall_if),
        .flush(flush_if_id),
        .pc_in(pc_current),
        .instr_in(instr_if),
        .pc_out(pc_id),
        .instr_out(instr_id)
    );

    // =====================================================
    // ID STAGE
    // =====================================================
    wire [6:0] opcode, funct7;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] funct3;
    wire [31:0] imm;

    decoder dec (
        .instr(instr_id),
        .opcode(opcode), .rd(rd),
        .funct3(funct3), .rs1(rs1), .rs2(rs2), .funct7(funct7),
        .imm(imm)
    );

    wire reg_write, mem_read, mem_write, mem_to_reg, alu_src, branch, jump;
    wire [2:0] alu_op;

    control_unit ctrl (
        .opcode(opcode), .funct3(funct3), .funct7(funct7),
        .reg_write(reg_write), .mem_read(mem_read), .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .alu_src(alu_src),
        .branch(branch), .jump(jump), .alu_op(alu_op)
    );

    wire [31:0] rs1_data_id, rs2_data_id;

    regfile rf (
        .clk(clk), .we(wb_reg_write),
        .rs1(rs1), .rs2(rs2),
        .rd(wb_rd), .wd(wb_data),
        .rd1(rs1_data_id), .rd2(rs2_data_id)
    );

    // =====================================================
    // EX STAGE
    // =====================================================
    wire [31:0] pc_ex, rs1_data_ex, rs2_data_ex, imm_ex;
    wire [4:0]  rs1_ex, rs2_ex, rd_ex;
    wire        reg_write_ex, mem_read_ex, mem_write_ex, mem_to_reg_ex;
    wire        alu_src_ex, branch_ex, jump_ex;
    wire [2:0]  alu_op_ex;

    id_ex_reg id_ex (
        .clk(clk), .rst(rst), .flush(flush_ex),
        .pc_in(pc_id),
        .rs1_data_in(rs1_data_id), .rs2_data_in(rs2_data_id),
        .imm_in(imm),
        .rs1_in(rs1), .rs2_in(rs2), .rd_in(rd),
        .reg_write_in(reg_write), .mem_read_in(mem_read),
        .mem_write_in(mem_write), .mem_to_reg_in(mem_to_reg),
        .alu_src_in(alu_src), .alu_op_in(alu_op),
        .branch_in(branch), .jump_in(jump),
        .pc_out(pc_ex),
        .rs1_data_out(rs1_data_ex), .rs2_data_out(rs2_data_ex),
        .imm_out(imm_ex),
        .rs1_out(rs1_ex), .rs2_out(rs2_ex), .rd_out(rd_ex),
        .reg_write_out(reg_write_ex), .mem_read_out(mem_read_ex),
        .mem_write_out(mem_write_ex), .mem_to_reg_out(mem_to_reg_ex),
        .alu_src_out(alu_src_ex), .alu_op_out(alu_op_ex),
        .branch_out(branch_ex), .jump_out(jump_ex)
    );

    hazard_unit hu (
        .id_ex_mem_read(mem_read_ex),
        .id_ex_rd(rd_ex),
        .if_id_rs1(rs1), .if_id_rs2(rs2),
        .stall_if(stall_if), .stall_id(stall_id),
        .flush_ex(hazard_flush_ex)
    );

    wire [1:0] forward_a, forward_b;

    forwarding_unit fu (
        .ex_rs1(rs1_ex), .ex_rs2(rs2_ex),
        .mem_rd(rd_exmem), .mem_reg_write(reg_write_exmem),
        .wb_rd(rd_wb), .wb_reg_write(reg_write_wb),
        .forward_a(forward_a), .forward_b(forward_b)
    );

    reg [31:0] alu_in_a;
    reg [31:0] rs2_forwarded;

    always @(*) begin
        case (forward_a)
            2'b10:   alu_in_a = alu_result_exmem;
            2'b01:   alu_in_a = wb_data;
            default: alu_in_a = rs1_data_ex;
        endcase
    end

    always @(*) begin
        case (forward_b)
            2'b10:   rs2_forwarded = alu_result_exmem;
            2'b01:   rs2_forwarded = wb_data;
            default: rs2_forwarded = rs2_data_ex;
        endcase
    end

    wire [31:0] alu_in_b = alu_src_ex ? imm_ex : rs2_forwarded;

    wire [31:0] alu_result_ex;
    wire        alu_zero;

    alu alu_inst (
        .a(alu_in_a), .b(alu_in_b), .alu_op(alu_op_ex),
        .result(alu_result_ex), .zero(alu_zero)
    );

    assign branch_taken = branch_ex && alu_zero;
    assign pc_next = branch_taken ? (pc_ex + imm_ex) : (pc_current + 32'd4);

    // =====================================================
    // MEM STAGE
    // =====================================================
    ex_mem_reg ex_mem (
        .clk(clk), .rst(rst),
        .alu_result_in(alu_result_ex),
        .rs2_data_in(rs2_forwarded),
        .rd_in(rd_ex),
        .reg_write_in(reg_write_ex),
        .mem_read_in(mem_read_ex),
        .mem_write_in(mem_write_ex),
        .mem_to_reg_in(mem_to_reg_ex),
        .alu_result_out(alu_result_exmem),
        .rs2_data_out(rs2_data_exmem),
        .rd_out(rd_exmem),
        .reg_write_out(reg_write_exmem),
        .mem_read_out(mem_read_exmem),
        .mem_write_out(mem_write_exmem),
        .mem_to_reg_out(mem_to_reg_exmem)
    );

    wire [31:0] read_data_mem;

    dmem dmem_inst (
        .clk(clk),
        .mem_read(mem_read_exmem),
        .mem_write(mem_write_exmem),
        .addr(alu_result_exmem),
        .write_data(rs2_data_exmem),
        .read_data(read_data_mem)
    );

    // =====================================================
    // WB STAGE
    // =====================================================
    mem_wb_reg mem_wb (
        .clk(clk), .rst(rst),
        .alu_result_in(alu_result_exmem),
        .read_data_in(read_data_mem),
        .rd_in(rd_exmem),
        .reg_write_in(reg_write_exmem),
        .mem_to_reg_in(mem_to_reg_exmem),
        .alu_result_out(alu_result_wb),
        .read_data_out(read_data_wb),
        .rd_out(rd_wb),
        .reg_write_out(reg_write_wb),
        .mem_to_reg_out(mem_to_reg_wb)
    );

    assign wb_data      = mem_to_reg_wb ? read_data_wb : alu_result_wb;
    assign wb_rd        = rd_wb;
    assign wb_reg_write = reg_write_wb;

    // =====================================================
    // Debug outputs
    // =====================================================
    assign pc_debug           = pc_current;
    assign alu_result_debug   = alu_result_ex;
    assign wb_data_debug      = wb_data;
    assign wb_rd_debug        = wb_rd;
    assign wb_reg_write_debug = wb_reg_write;
    assign x6_debug           = rf.registers[6]; // <--- ADDED

endmodule