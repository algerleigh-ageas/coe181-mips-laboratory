# LAB 8 — Single-Cycle MIPS Control: To-do List

**Source:** [Official Lab 8 manual](../LAB8/COE181.1%20Computer%20Organization%20and%20Architecture%20Laboratory%20-%20Lab%208.pdf). All boxes start unchecked; existing code is not tested. Extra tests are suggested workflow checks, not separate instructor deliverables. No deadline/platform assumed.

**Lab completion status:** NOT DONE (completion not yet verified)

**Progress:** Sprint 0 scaffold prepared; local installation pending | **Last worked on:** 2026-12-11 | **Blockers:** Local extraction of instructor resources; Tasks 1–5, synthesis, evidence and interview pending.

**Completion rule:** Change the lab completion status to DONE only after all instructor-required tasks and deliverables are completed and verified, including the interview where required. Optional recommendations do not block completion. An unverified lab remains NOT DONE in this tracker even if work exists elsewhere.

## Prerequisites and resources
- [ ] Continue LAB7 project; group of two; synthesizable RTL except testbenches.
- [x] Read [standalone HTML](../LAB8/LAB8_Standalone.html) for ALU and serial register tables.
- [ ] Install updated async_memory.v (initializes memory to 32'hADADADAD), Lab 7 tests and No-Branch Hello World locally. Original instructor files retrieved and verified; local-only because public redistribution permissions are unverified. See [LAB8 README](../LAB8/README.md).
- [x] Prepare isolated LAB8 scaffold from LAB7; preserve LAB7 source and evidence.
## Task 1 — Control module/schematic
- [ ] List mux selects, ALU function code, register write and memory control signals.
- [ ] Create control module with instruction input and all output ports; connect to datapath and update labeled schematic.
## Task 2 — Control implementation
- [ ] Decode LW, SW, ADD, ADDI, SUB, AND, OR, NOR, XOR.
- [ ] Combinational always @(*); assign every output on every path; no x don't-care assignments.
- [ ] Use recovered ALU Func_in table; no branch/jump support yet.
## Task 3 — Unit test
- [ ] Create control testbench covering at least one of each required instruction type; verify every output and capture waveform.
## Task 4 — Processor test, 5 us
- [ ] Extract lab7-test.inst_rom.memh, lab7-test.data_ram0–3.memh, .dis and .spim.s; path without spaces. Manual example uses older lab6-test filename; use actual supplied filename.
- [ ] Set INIT_PROGRAM and INIT_PROGRAM0–3 to matching ROM/RAM images.
- [ ] Use testbench.v; confirm PC reset to 32'h003FFFFC.
- [ ] Compare .dis with waveforms: first instruction at 0x00400000 is 0x200a4000 (addi t2,zero,16384); verify register 10 receives 0x4000.
- [ ] Simulate 5 us; capture all register values including human-readable hex words in registers 11–13, and waveform of all processor.v wires.
- [ ] Run synthesis/place and route; record Fmax, minimum period (ns), total logic elements and total registers.
## Task 5 — No-Branch Hello World, 1 us
- [ ] Load nbhelloworld.inst_rom.memh and four matching data RAM images; retain .dis/.spim.s.
- [ ] Review serial addresses 0xFFFF0000/0004/0008/000C; no-branch program does not poll Write Ready.
- [ ] Simulate 1 us; capture ModelSim messages panel and all processor.v wires; compare behavior with SPIM.
## Interview
- [ ] Demonstrate No-Branch Hello World output at 1 us and all processor.v signals.
- [ ] Repeat the above at 5 us as interview section requests.
- [ ] State Fmax, total logic elements and total registers.
## Architect's Corner
- [ ] Discuss opcode/control logic complexity and effect of additional complex instructions on clock speed (also repeated in In-Lab Tasks).
## Required report
- [ ] Labeled updated schematic (Task 1).
- [ ] Control testbench waveform (Task 3).
- [ ] lab7-test register screenshot at 5 us and nbhelloworld console screenshot.
- [ ] Task 4/5 all-wire waveforms and synthesis statistics including minimum period.
- [ ] Fmax, total logic elements and total registers from Quartus.
- [ ] Architect's Corner response.
- [ ] Recommended: retain working project and testbenches for LAB9.

## Completion log
| Date | Completed work / evidence path | Remaining issues |
|---|---|---|
| 2026-12-11 | LAB8 scaffold and Quartus project prepared; official resources retrieved and verified separately. | Local extraction and tool verification; control and all Lab 8 tests pending. |

- [ ] Final review against manual before submission.
