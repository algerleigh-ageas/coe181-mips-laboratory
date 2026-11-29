# LAB 9 — Single-Cycle MIPS Branches: To-do List

**Source:** [Official Lab 9 manual](../LAB9/COE181.1%20Computer%20Organization%20and%20Architecture%20Laboratory%20-%20Lab%209.pdf). All boxes start unchecked; existing code is not tested. Extra tests are suggested workflow checks, not separate instructor deliverables. No deadline/platform assumed.

**Lab completion status:** NOT DONE (completion not yet verified)

**Progress:** Not assessed | **Last worked on:** ______ | **Blockers:** ______

**Completion rule:** Change the lab completion status to DONE only after all instructor-required tasks and deliverables are completed and verified, including the interview where required. Optional recommendations do not block completion. An unverified lab remains NOT DONE in this tracker even if work exists elsewhere.

## Prerequisites and resources
- [ ] Continue LAB8 project; group of two; synthesizable RTL except testbenches.
- [ ] Read [standalone HTML](../LAB9/LAB9_Standalone.html) with all workbook tables.
- [ ] Obtain Lab 8 files (lab8-files.zip: benchmarks) and Lab 8 tests (lab8test.zip: simple testbench/assembly) from instructor Files links; absent from repository at checklist creation.
- [ ] Set instruction ROM ADDR_WIDTH(10) as specified; retain PC_next and INIT_PROGRAM.
- [ ] Refer to textbook p. A-50 encoding and Figure 4.24 p. 271 for branches (does not include JR/JAL/JALR).
## Task 1 — Final datapath schematic and implementation
- [ ] Update schematic and implement additional logic/control; new modules as needed (4-input mux, zero extender, etc.).
- [ ] Retain LAB8 instructions; implement workbook subset:
  - [ ] BEQ, BNE, BLTZ, BGEZ, BLEZ, BGTZ, JUMP, JR, JAL, JALR.
  - [ ] LB, LH, SB, SH, LBU, LHU.
  - [ ] ADDU, ADDIU, SUBU, ANDI, ORI, XORI, LUI, SLT, SLTU.
- [ ] Implement conditional branches, jumps and jump-and-link; no branch delay slot.
- [ ] Set data_memory.size_in: SB=2'b00, SH=2'b01, word write=2'b11.
- [ ] Implement byte/half selection and sign extension for LB/LH, zero extension for LBU/LHU. Example: word 0x80000000 at byte offset 3 → LB=0xFFFFFF80, LBU=0x00000080.
- [ ] No load delay slot.
## Task 2 — Control signal table
- [ ] One row for each actual control output; columns for each instruction or identical instruction group.
- [ ] Fill values for all implemented instructions; verify against final schematic.
## Task 3 — Per-instruction simulation
- [ ] Load ROM and four data RAM images via INIT_PROGRAM parameters; use supplied simple testbench.
- [ ] Simulate each instruction, inspect all internal processor signals cycle-by-cycle.
- [ ] Recommended: test taken/not-taken branches and signed/unsigned loads.
## Task 4 — Benchmarks
- [ ] Run No Branch Hello World for interview/comparison.
- [ ] Run Hello World with branches; verify ready polling and console output.
- [ ] Run Fibonacci; verify first ten values 0,1,1,2,3,5,8,13,21,34.
- [ ] Simulate until programs finish; measure instruction and cycle counts; capture console evidence.
## Task 5 — Synthesis/place and route
- [ ] Run full Quartus flow; record Fmax, minimum period (ns), total logic elements, total registers and critical path.
## Interview and performance table
- [ ] Show final schematic and all three benchmarks in ModelSim; complete table and state critical path/Fmax.

| Metric | No Branch Hello World | Hello World | Fib |
|---|---|---|---|
| Instructions excluding NOPs in *.dis file | | | |
| Cycles | | | |
| CPI | | | |

**Manual ambiguity:** text defines CPI as instructions/cycles, but standard CPI is cycles/dynamically executed instructions. Static disassembly counts excluding NOPs can differ from dynamic counts with loops. Preserve the requested table, record dynamic counts separately where possible and confirm the instructor's expected counting/formula convention.
## Architect's Corner
- [ ] Explain measured CPI, single-cycle expectation, runtime improvement and architectural limitation.
## Required report
- [ ] Final datapath schematic including branch/jump logic.
- [ ] Completed control signal table.
- [ ] Hello World and Fibonacci benchmark evidence (ModelSim console screenshots accepted).
- [ ] Performance table for all three benchmarks.
- [ ] Synthesis/critical path report with Fmax; retain minimum period, logic elements and registers requested in Task 5.
- [ ] Concluding Architect's Corner paragraph.
- [ ] Recommended: retain final RTL, testbench, project, waveforms and benchmark files.

## Completion log
| Date | Completed work / evidence path | Remaining issues |
|---|---|---|
| | | |

- [ ] Final review against manual before submission.
