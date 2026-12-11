# LAB 8 — Single-Cycle MIPS Control: To-do List

**Source:** [Official standalone manual](../LAB8/LAB8_Standalone.html). See [LAB8 README](../LAB8/README.md) and [evidence index](../LAB8/images/README.md).

**Lab completion status:** NOT DONE (functional tests successful; final evidence/report/interview not yet complete).

**Progress (2026-12-12):** 15/15 control checks, 9/9 integrated checks, Hello World 11/11 characters at 1 us and 5 us, full compilation and two Fmax results recorded. All locally produced benchmark source/configuration and terminal logs are committed. Do not mark DONE until instructor-required evidence and interview are complete.

## Prerequisites and resources
- [x] Preserve LAB7 and prepare LAB8 scaffold.
- [x] Obtain updated instructor async_memory.v and both benchmark archives locally; retain original source and initialization files outside public Git.
- [x] Review ALU and serial register tables.
- [ ] Confirm group-of-two requirement and instructor acceptance of Icarus/GTKWave in place of ModelSim.

## Task 1 — Control module/schematic
- [x] Identify all control outputs and implement/connect the controller.
- [x] Add control.v to Quartus and generate labeled RTL schematic.
- [x] Commit [three schematic screenshots](../LAB8/images/README.md) and RTL.

## Task 2 — Instruction decoding
- [x] Decode LW, SW, ADD, ADDI, SUB, AND, OR, NOR, XOR.
- [x] Use combinational logic with definite outputs and correct ALU codes.

## Task 3 — Control unit verification
- [x] Verify all seven outputs for each required instruction type; 15/15 checks passed. [Waveform](../LAB8/images/control_tb_waveform.webp) | [Log](../LAB8/results/control_tb_terminal.txt).

## Task 4 — Processor test, 5 us
- [x] Configure PC reset, benchmark ROM and RAM paths.
- [x] Verify first PC, instruction and R10 write; simulate 5 us and compare all expected register values (9/9 checks).
- [x] Archive [full terminal log](../LAB8/results/lab7-test_terminal.txt) and [all processor wires waveform](../LAB8/images/lab7_test_processor_5us.webp).
- [x] Archive initial register waveform.
- [ ] Replace register screenshot with all 32 named signals and cursor at 5 us.
- [x] Run full synthesis/place and route and record Fmax, minimum period, ALMs and registers. [Timing summary](../LAB8/results/timing_summary.md).
- [ ] Review setup and hold slack, applicable timing models and remaining warnings/unconstrained I/O; no full closure claim yet.

## Task 5 — No-Branch Hello World
- [x] Configure separate processor_hello.v and hello_tb.v with matching memory images.
- [x] Review memory-mapped serial addresses and absence of Write Ready polling.
- [x] Run 1 us simulation; exact Hello World output, 11/11 bytes. [Log](../LAB8/results/hello_1us_terminal.txt).
- [x] Run 5 us interview repetition; exact Hello World output, 11/11 bytes. [Log](../LAB8/results/hello_5us_terminal.txt).
- [x] Archive [ASCII serial output waveform](../LAB8/images/hello_serial_ascii_1us.webp).
- [ ] Capture full processor wire waveforms at 1 us and 5 us.
- [ ] Capture required console screenshot (ModelSim or approved alternative).
- [ ] Compare with actual SPIM execution; manual predicts only first character prints in SPIM.

## Architect's Corner
- [x] Prepare [draft explanation](../LAB8/architects_corner.md).
- [ ] Student review and interview preparation.

## Report and interview
- [x] Schematic, control tests, full logs and synthesis statistics archived.
- [ ] Complete remaining screenshots above and final laboratory report.
- [ ] Demonstrate both Hello World runs, all processor wires and synthesis statistics; answer Architect's Corner.
- [ ] Confirm actual submission and interview completion.

## Known limitation
The inherited instructor serial_buf.v never asserts serial read enable on Read Data access. It does not affect the output-only benchmark. Documented in the [README](../LAB8/README.md); review and test before making a later RTL change. Preserve this verified Lab 8 baseline for LAB9.

## Completion log
| Date | Evidence / completed work | Outstanding |
|---|---|---|
| 2026-12-11 | Scaffold, local instructor resources, 15/15 controller checks and integrated RTL schematic. | Benchmarks and full synthesis. |
| 2026-12-12 | Lab 7 5 us 9/9; Hello World at 1 and 5 us 11/11 each; successful Quartus flow and Fmax screenshots; source, logs and screenshot archive published. | Remaining screenshots, slack review, SPIM, report and interview. |
| 2026-12-12 | Repository documentation reconciled with actual recorded results; Architect's Corner draft and timing record added. | No fresh simulation/compilation performed; unresolved evidence remains open. |
