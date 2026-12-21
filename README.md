# RV32I Single-Cycle Processor

A modular, single-cycle RISC-V processor written in synthesizable Verilog for
the ZedBoard (XC7Z020). This project implements an RV32I instruction subset.

## Status

- RTL development: complete.
- Full-CPU behavioral simulation: passed.
- Full-CPU Vivado synthesis with `riscv_top` as top: complete.
- FPGA board implementation, constraints, bitstream, and hardware testing:
  pending.

Vivado project and full-CPU synthesis reports are not included in this repo.

## Design

The RTL is in [`RTL/`](RTL/), with separate unit and integration testbenches in
[`Testbench/`](Testbench/). The CPU includes a program counter, instruction
memory, control unit, register file, immediate generator, ALU, branch
comparator, data memory, and write-back mux.

Implemented instructions include integer arithmetic and logic, loads/stores,
branches, jumps, `LUI`, and `AUIPC`. This is an RV32I subset, not full ISA
compliance. Data memory is 64 KiB, little-endian, with asynchronous reads.

## Simulation

The sample assembly program was assembled with RARS. Its machine code is in
[`Program/risc_v_test.hex`](Program/risc_v_test.hex) and is loaded by the
instruction memory with `$readmemh`.

In Vivado, add the files in `RTL/` as design sources, choose `tb_riscv` from
`Testbench/` as the simulation top, and ensure the ROM file is available to the
simulator.

## FPGA work remaining

Add ZedBoard pin and clock constraints, review the full-CPU utilization and
timing reports, then implement and test on hardware. No XDC or bitstream is
included yet.
