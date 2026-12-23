//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 13:39:56
// Design Name: 
// Module Name: hazard_unit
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

module hazard_unit (
    // Signals from ID/EX pipeline register (the instruction currently in EX)
    input  wire       id_ex_mem_read,
    input  wire [4:0] id_ex_rd,

    // Source registers from IF/ID pipeline register (the instruction currently in ID)
    input  wire [4:0] if_id_rs1,
    input  wire [4:0] if_id_rs2,

    // Control signals to freeze the pipeline
    output wire       stall_if,    // Freeze PC and IF/ID register
    output wire       stall_id,    // Freeze IF/ID register (same as stall_if usually)
    output wire       flush_ex     // Zero out ID/EX register (insert bubble)
);

    // Load-use hazard condition:
    // 1. The instruction in EX is a load (MemRead is high)
    // 2. The destination of the load matches either source of the instruction in ID
    // 3. The destination is not x0
    assign stall_if = id_ex_mem_read && (id_ex_rd != 5'd0) && 
                      ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2));

    // We usually stall IF and ID together
    assign stall_id = stall_if;

    // Flush the EX stage to insert a bubble (NOP)
    assign flush_ex = stall_if;

endmodule
