# RV32I Single-Cycle Processor

A modular, single-cycle RISC-V processor written in synthesizable Verilog for
the ZedBoard (XC7Z020). This project implements an RV32I instruction subset.

## Status

- RTL development: complete.
- Full-CPU behavioral simulation: passed.
- Full-CPU Vivado synthesis with `riscv_top` as top: complete.
- FPGA hardware test on the ZedBoard: passed with the sample program.

Vivado project and full-CPU synthesis reports are not included in this repo.

## Design

The RTL is in [`RTL/`](RTL/), with separate unit and integration testbenches in
[`Testbench/`](Testbench/). The CPU includes a program counter, instruction
memory, control unit, register file, immediate generator, ALU, branch
comparator, data memory, and write-back mux.

Implemented instructions include integer arithmetic and logic, loads/stores,
branches, jumps, `LUI`, and `AUIPC`. This is an RV32I subset, not full ISA
compliance. Data memory is 64 KiB, little-endian, with asynchronous reads.

![Datapath](Resources/full_datapath.png)

## Simulation

The sample assembly program was assembled with RARS. Its machine code is in
[`Program/risc_v_test.hex`](Program/risc_v_test.hex) and is loaded by the
instruction memory with `$readmemh`.

In Vivado, add the files in `RTL/` as design sources, choose `tb_riscv` from
`Testbench/` as the simulation top, and ensure the ROM file is available to the
simulator.

The Vivado simulation of the sample program:

![Vivado simulation waveform](Resources/vivado_simulation.png)

RARS gives the same values in x1 to x5:

![RARS registers](Resources/rars_registers.png)

## FPGA hardware result

The CPU ran the sample program on the ZedBoard (XC7Z020). The registers, read
through a Vivado VIO core, match the simulation: x1 to x5 are `0xA`, `0x5`,
`0xF`, `0x5`, `0x5`, and the PC stops at `0x14`. The register contents
were verified with no errors. The VIO wrapper, constraints and bitstream are
not included in this repo.

Registers read from the ZedBoard:

![Registers read from the ZedBoard](Resources/fpga_hardware_result.png)

Vivado after programming the board:

![Vivado message after programming](Resources/fpga_programmed.png)
