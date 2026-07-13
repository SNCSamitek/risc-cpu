<div align="center">

# ⚡ risc-cpu

### A single-cycle RV32I(M) RISC-V CPU, written from scratch in VHDL

![VHDL](https://img.shields.io/badge/HDL-VHDL-orange)
![ISA](https://img.shields.io/badge/ISA-RV32I%20%2B%20M--ext-blue)
![Sim](https://img.shields.io/badge/simulated-QuestaSim%2FModelSim-brightgreen)
![Synthesis](https://img.shields.io/badge/Vivado%20project-included-lightgrey)

</div>

---

## 🧩 Overview

`risc-cpu` is a **single-cycle, Harvard-architecture RISC-V core** implementing the RV32I base integer instruction set, with ALU opcode space already reserved for the **M extension** (MUL/DIV/REM). It's built as a clean, structural VHDL design — one entity per pipeline stage, wired together in a single top-level `cpu.vhd`.

The whole datapath below is generated directly from the actual signal wiring in `cpu.vhd` — not a generic textbook diagram.

![RISC-V single-cycle datapath](docs/datapath.svg)

## ✨ Features

- 🧠 **RV32I base ISA** — R/I/S/B/U/J instruction formats, all decoded in `instr_decoder.vhd`
- ➗ **ALU opcode space for RV32M** — MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM, REMU already defined in `alu_pkg.vhd`
- 🏗️ **Harvard memory model** — separate instruction and data BRAMs (`fetch_unit`'s internal memory vs. the top-level `memory` instance)
- 🔀 **Full control flow** — branches (via ALU `isZero`), `JAL`, and `JALR` with correct `pc+4` writeback for link registers
- 📐 **LUI / AUIPC support** — dedicated ALU input muxing for both
- 🧪 **Simulated in QuestaSim/ModelSim** with per-module `.do` scripts and waveform dumps

## 🗺️ Architecture

| Module | File | Responsibility |
|---|---|---|
| `fetch_unit` | `fetch_unit.vhd` | Program counter + instruction memory, handles normal/branch PC updates |
| `instr_decoder` | `instr_decoder.vhd` | Splits the instruction into opcode/rd/rs1/rs2/funct3/funct7 + immediate generation |
| `control_unit` | `control_unit.vhd` | Decodes opcode/funct3/funct7 into ALU op select + control signals |
| `reg_file` | `reg_file.vhd` | 32 × 32-bit register file, 2 read ports / 1 write port |
| `alu` | `alu.vhd` + `alu_pkg.vhd` | Arithmetic/logic core, opcode space reserved for RV32M |
| `memory` | `memory.vhd` | Data memory (also reused inside `fetch_unit` for instruction memory) |
| `cpu` | `cpu.vhd` | Top-level structural wiring of all of the above |

## 📁 Project structure

```
risc-cpu/
├── cpu.vhd                # Top-level structural CPU
├── fetch_unit.vhd          # PC + instruction memory
├── instr_decoder.vhd       # Instruction decode + immediate generation
├── control_unit.vhd        # Control signal generation
├── reg_file.vhd            # Register file
├── alu.vhd / alu_pkg.vhd   # ALU + opcode constants
├── memory.vhd              # Data memory
├── fet_pkg.vhd              # Fetch/PC-mode constants
├── do/                      # ModelSim/QuestaSim simulation scripts (per module)
├── docs/
│   └── datapath.svg        # Architecture diagram (this README's image)
└── vivado/
    └── riscv-cpu/           # Vivado project for synthesis & implementation
```

## 🧪 Simulation

Each module has its own `.do` script under `do/` for standalone unit simulation in ModelSim/QuestaSim, plus a full `cpu.do` that drives the whole core:

```tcl
vsim -voptargs=+acc work.cpu
radix hexadecimal
add wave /cpu/register_file_inst/reg_file
add wave /cpu/pc_out
add wave /cpu/instruction
add wave /cpu/alu_result
# clock starts LOW, rises at 5ns, period 10ns
force clk 0 0ns, 1 5ns -r 10ns
force reset 1
```

The most recent recorded run (`transcript`) compiled all eight modules cleanly and completed with **0 errors, 14 warnings** — all warnings are benign `NUMERIC_STD.TO_INTEGER: metavalue detected` messages at time 0, before `reset` has propagated through memory, which is expected and clears on the first clock edge.

To reproduce:

```bash
vsim -do do/cpu.do
```

## 🔧 Synthesis (Vivado)

A Vivado project (`vivado/riscv-cpu/riscv-cpu.xpr`) is included for synthesis and implementation on real hardware. To run it yourself:

```tcl
# from the Vivado Tcl console
open_project vivado/riscv-cpu/riscv-cpu.xpr
launch_runs synth_1
wait_on_run synth_1
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
```

Once you've run synthesis and implementation for your target part, drop your actual numbers in here:

| Resource | Used | Available | Utilization |
|---|---|---|---|
| LUTs | — | — | — |
| Flip-Flops | — | — | — |
| BRAM | — | — | — |
| Fmax | — | — | — |

*(Left blank intentionally — fill in with your real `utilization_synth.rpt` / `timing_summary.rpt` numbers after running the flow above on your target board.)*

## 🚧 Roadmap

- [ ] Wire up actual MUL/DIV/REM datapath logic in the ALU (opcodes are reserved, implementation pending)
- [ ] Pipeline the design (fetch/decode/execute/mem/writeback)
- [ ] Hazard detection + forwarding once pipelined
- [ ] Memory-mapped I/O for a real FPGA demo (UART, LEDs, etc.)

## 📄 License

No license specified yet — add one (e.g. MIT) if you plan to share or accept contributions.
