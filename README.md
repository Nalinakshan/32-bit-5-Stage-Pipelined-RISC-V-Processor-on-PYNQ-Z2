<div align="center">

# ⚡ 32-bit 5-Stage Pipelined RISC-V Processor

### From Verilog to blinking silicon on the PYNQ-Z2

![ISA](https://img.shields.io/badge/ISA-RV32I%20subset-283272?style=for-the-badge&logo=riscv&logoColor=white)
![HDL](https://img.shields.io/badge/HDL-Verilog-ff6f00?style=for-the-badge)
![Board](https://img.shields.io/badge/FPGA-PYNQ--Z2-e01f27?style=for-the-badge)
![Tool](https://img.shields.io/badge/Tool-Vivado-2e7d32?style=for-the-badge)

<img src="board1.jpeg" alt="PYNQ-Z2 LEDs showing 13 in binary" width="600">

**💡 The CPU computes 13 and shows it on the LEDs: `1101`**

</div>

---

## 🧠 Architecture

```mermaid
flowchart LR
    IF["📥 IF<br/>Fetch"] --> ID["🔍 ID<br/>Decode"] --> EX["⚙️ EX<br/>Execute"] --> MEM["💾 MEM<br/>Memory"] --> WB["✅ WB<br/>Write back"]
    MEM -. forward .-> EX
    WB -. forward .-> EX
    EX -. branch flush .-> IF
```

## ✨ Highlights

- 🔀 **Data forwarding** from the MEM and WB stages
- ⏸️ **Hazard detection** with a one-cycle load-use stall
- 🌿 **Branch handling** in EX, with a pipeline flush
- 🧪 **14 SystemVerilog testbenches**, from single modules to the full core

## 🎯 The demo program

```asm
addi x1, x0, 5      # x1 = 5
addi x2, x0, 3      # x2 = 3
add  x3, x1, x2     # x3 = 8
sub  x4, x3, x1     # x4 = 3
sw   x3, 0(x0)      # mem[0] = 8
lw   x5, 0(x0)      # x5 = 8
add  x6, x5, x1     # x6 = 13  -> LEDs
```

| LED | LD3 | LD2 | LD1 | LD0 |
|:---:|:---:|:---:|:---:|:---:|
| **State** | 🟢 | 🟢 | ⚫ | 🟢 |
| **Bit** | 1 | 1 | 0 | 1 |

## 📜 Instruction support

| Status | Instructions |
|---|---|
| ✅ Implemented | `ADD` `SUB` `OR` `XOR` `SLT` `SLL` `SRL` `ADDI` `ORI` `XORI` `SLTI` `SLLI` `SRLI` `LW` `SW` `BEQ` |
| 🐞 Known bugs | `AND`/`ANDI` execute as `SLT`; `BNE` and other branches behave as `BEQ`; `LUI` is correct only if the register in bits 19:15 is zero |
| 🚧 Roadmap | `JAL` `JALR` `AUIPC` `SRA` `SLTU`, byte and half-word loads/stores |

## 📂 Repository layout

```
├── code/          # Verilog design (.v) and testbenches (.sv)
├── riscv_core/    # Vivado project
├── board.jpg
└── README.md
```

## 🚀 Quick start

**Simulate** with Icarus Verilog:

```bash
iverilog -g2012 -o sim.vvp code/*.v code/tb_riscv_core.sv
vvp sim.vvp
```

**Run on hardware:** open `riscv_core/riscv_core.xpr` in Vivado, generate the bitstream (top module `pynq_top`) and program the PYNQ-Z2.

> **Note:** the core runs on the 125 MHz board clock divided by 4. This divided clock has no timing constraint yet.
