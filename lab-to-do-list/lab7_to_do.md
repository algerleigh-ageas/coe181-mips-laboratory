# LAB 7 — Single Cycle Datapath: To-do List

**Source:** [Official standalone manual](../LAB7/LAB7_Standalone.html) | [Laboratory report and evidence](../LAB7/README.md)

**Lab completion status:** NOT DONE (final completion not yet verified)

**Progress:** Technical implementation and report documentation substantially complete | **Last worked on:** 2026-12-11 | **Outstanding:** Review 33 synthesis warnings; formal submission and interview.

**Completion rule:** Mark DONE only when all instructor-required tasks and deliverables, including the interview where required, are completed and verified. Optional work does not block completion.

## Prerequisites and resources
- [x] LAB6 conceptual trace completed (previously reported).
- [x] Create Quartus project targeting Cyclone V 5CSEMA5F31C6; project files committed.
- [x] Obtain instructor modules and zero-length blank.memh.
- [x] Include inst_rom.v, alu.v, data_memory.v, async_memory.v, serial_buf.v and processor testbench.
- [x] Use modular synthesizable RTL and required processor interface.
- [ ] Confirm group/interview requirements and any remaining manual review with instructor.

## Question 1 — Register file
- [x] Implement 32 × 32-bit register file with asynchronous reads, positive-edge enabled writes and register-zero protection.
- [x] Write self-checking testbench; all 11 recorded checks passed.
- [x] Capture waveform of all register file ports, including the attempted write to register zero.

## Question 2 — Integration
- [x] Implement PC, parameterized MUX, adder and sign extender; all 25 recorded checks passed.
- [x] Preserve Lab 7 default PC reset address 32'h00400000.
- [x] Instantiate all modules; use descriptive signals, correct widths and PC_next for the ROM address.
- [x] Tie data_memory.size_in to 2'b11 and connect matching serial ports.
- [x] Use empty blank.memh for the ROM and all four data-memory initialization parameters. Relative paths work from LAB7.
- [x] Run integrated smoke simulation; completed at 500 ns with expected empty-file warnings.
- [x] Run Quartus Analysis & Synthesis; zero errors, 33 warnings.
- [ ] Inspect and resolve any concerning synthesis warnings.
- [ ] Before Lab 8 program execution, verify reset address 32'h003FFFFC and PC_next timing (next-lab handoff; not a Lab 7 design change).

## Question 3 — Schematic and interview
- [x] Generate RTL schematic and retain overview, stitched schematic and close-ups showing module labels and bus widths.
- [ ] Demonstrate code, register file waveform, datapath and schematic in the required interview.
- Optional control module stub deferred to Lab 8.

## Architect's Corner
- [x] Explain slowest-instruction clock period and faster-instruction inefficiency.

## Required report
- [x] Final commented register_file.v and processor.v available.
- [x] Register file testbench and waveform available.
- [x] RTL schematic and close-ups available.
- [x] Architect's Corner answer included in README.
- [x] Retain full Quartus project settings and modules for Lab 8.
- [ ] Complete any separate formal submission document required by the instructor and confirm submission.
- [ ] Final review of warning messages and submission/interview requirements before marking DONE.

## Completion log
| Date | Completed work / evidence | Remaining issues |
|---|---|---|
| 2026-12-11 | [Lab 7 report](../LAB7/README.md), 36 recorded component checks, integrated smoke test, Quartus Analysis & Synthesis, RTL schematic, Architect's Corner | 33 synthesis warnings unclassified; formal submission and interview unverified. |

Instruction execution is intentionally deferred to Lab 8; do not treat the Lab 7 smoke test as a functional CPU benchmark.
