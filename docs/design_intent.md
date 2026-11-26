
# RV32I Pipelined Processor

## 1. Project Overview

The objective of this project is to design, implement
and verify a 32-bit RISC-V pipelined processor using
SystemVerilog.

The design shall be modular, parameterizable,
synthesizable and easy to verify.

## 2. Main Features

- RV32I instruction set.
- 32-bit data and address buses.
- Five-stage pipeline architecture.
- 32 general-purpose registers of 32 bits.
- Separate instruction and data memories.
- Little-endian memory organization.
- Single external clock.
- Active-low asynchronous reset.
- Initial Program Counter value of zero.

## 3. Pipeline Stages

The processor shall implement five stages:

- Instruction Fetch (IF).
- Instruction Decode (ID).
- Execution (EX).
- Memory Access (MEM).
- Write Back (WB).

Pipeline registers shall separate consecutive stages:

- IF/ID.
- ID/EX.
- EX/MEM.
- MEM/WB.

## 4. Hazard Management

The processor shall implement:

- Hazard Detection Unit.
- Forwarding Unit.
- Branch Prediction Unit.

The processor shall support pipeline stalls,
data forwarding and pipeline flushing when required.

## 5. Design Hierarchy

The design shall be organized into four levels:

- Level 1: Top-level processor.
- Level 2: Five pipeline stages.
- Level 3: Internal components of each stage.
- Level 4: Individual RTL module implementations.

Common components shall be reusable and parameterizable.

## 6. Verification

Individual modules shall be verified using testbenches.

Integration tests shall verify instruction execution,
memory operations, data hazards and control hazards.

Simulation results shall be analyzed using waveforms.

## 7. Project Scope

The project focuses on RTL design and simulation.

External peripherals, interrupts and physical FPGA
implementation are outside the proposed scope.

## 8. Development Tools

- Visual Studio Code.
- SystemVerilog.
- Icarus Verilog.
- GTKWave.
- Git and GitHub.
