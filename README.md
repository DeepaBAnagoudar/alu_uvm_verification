# 8-bit ALU — RTL Design & Verification

A from-scratch 8-bit Arithmetic Logic Unit, designed and self-verified as
a first hands-on RTL/DV project.

## Features
- 8-bit operands, 3-bit opcode select
- Operations: ADD, SUB, AND, OR, XOR, NOT, SHL, SHR
- Flags: zero, carry/borrow

## Tools used
- Editor: VS Code
- Simulator: ModelSim Intel FPGA Edition 2020.1
- Version control: Git

## How to run the simulation
```bash
cd sim
vlog ../rtl/alu_8bit.v ../tb/alu_8bit_tb.v
vsim -c alu_8bit_tb -do "run -all; quit"
```

## Docs
- [Design spec](docs/spec.md)
- [Test plan](docs/test_plan.md)

## Verification approach

This project was verified in two escalating phases:
1. A self-checking directed + randomized testbench with SVA assertions
   and functional coverage (`tb/alu_8bit_tb.sv`)
2. A full UVM verification environment (`tb/alu_if.sv` through
   `tb/alu_tb_top.sv`), reusing the same DUT

Both phases achieved 100% functional coverage with 0 failures.
Directed testbench ran on ModelSim Intel FPGA Edition; UVM environment
ran on Aldec Riviera-PRO via EDA Playground (due to ModelSim FPGA
Edition's licensing restrictions on covergroup/UVM).