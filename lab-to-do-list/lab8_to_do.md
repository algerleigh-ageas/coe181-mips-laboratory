# LAB 8 — Single-Cycle MIPS Control: To-do List

**Source:** [Official Lab 8 manual](../LAB8/COE181.1%20Computer%20Organization%20and%20Architecture%20Laboratory%20-%20Lab%208.pdf). Checks are updated against recorded local evidence; local source publication is tracked separately. Extra tests are suggested workflow checks, not separate instructor deliverables. No deadline/platform assumed.

**Lab completion status:** NOT DONE (completion not yet verified)

**Progress:** Control tests 15/15; correct integrated source and QSF committed; RTL schematic visually reviewed; Task 4 benchmark testbench prepared | **Blockers:** Archive RTL screenshots; execute Task 4, final synthesis/timing, Task 5, report and interview.

**Completion rule:** Change the lab completion status to DONE only after all instructor-required tasks and deliverables are completed and verified, including the interview where required. Optional recommendations do not block completion. An unverified lab remains NOT DONE in this tracker even if work exists elsewhere.

## Prerequisites and resources
- [ ] Continue LAB7 project; group of two; synthesizable RTL except testbenches.
- [x] Read [standalone HTML](../LAB8/LAB8_Standalone.html) for ALU and serial register tables.
- [x] Install updated async_memory.v (initializes memory to 32'hADADADAD), Lab 7 tests and No-Branch Hello World locally. Original instructor files retrieved and verified; local-only because public redistribution permissions are unverified. See [LAB8 README](../LAB8/README.md).
- [x] Prepare isolated LAB8 scaffold from LAB7; preserve LAB7 source and evidence.
## Task 1 — Control module/schematic
- [x] List mux selects, ALU function code, register write and memory control signals.
- [x] Create control module with instruction input and all output ports; connect to local datapath (Icarus compilation reported successful).
- [x] Add control.v to Quartus project and generate updated labeled schematic (three local screenshots visually reviewed; archive pending).
- [x] Commit local control.v, control_tb.v and integrated processor changes.
## Task 2 — Control implementation
- [x] Decode LW, SW, ADD, ADDI, SUB, AND, OR, NOR, XOR.
- [x] Combinational always @(*); assign every output on every path; no x don't-care assignments.
- [x] Use recovered ALU Func_in table; no branch/jump support yet.
## Task 3 — Unit test
- [x] Create control testbench covering at least one of each required instruction type; verify every output and capture waveform. Local simulation: 15/15 passed, 0 failed, 150 ns. [Waveform](../LAB8/images/control_tb_waveform.webp) | [Terminal results](../LAB8/results/control_tb_terminal.txt).
## Task 4 — Processor test, 5 us
- [x] Extract lab7-test.inst_rom.memh, lab7-test.data_ram0–3.memh, .dis and .spim.s; path without spaces. Manual example uses older lab6-test filename; use actual supplied filename.
- [x] Set INIT_PROGRAM and INIT_PROGRAM0–3 to matching ROM/RAM images.
- [x] Prepare testbench.v for 5 us; confirm PC reset to 32'h003FFFFC in source.
- [x] Derive benchmark register expectations from all 224 ROM/disassembly words; add nine automatic checks. Actual integrated simulation pending.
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
- [ ] Archive labeled updated schematic (Task 1; local screenshots reviewed).
- [x] Control testbench waveform (Task 3).
- [ ] lab7-test register screenshot at 5 us and nbhelloworld console screenshot.
- [ ] Task 4/5 all-wire waveforms and synthesis statistics including minimum period.
- [ ] Fmax, total logic elements and total registers from Quartus.
- [ ] Architect's Corner response.
- [ ] Recommended: retain working project and testbenches for LAB9.

## Completion log
| Date | Completed work / evidence path | Remaining issues |
|---|---|---|
| 2026-12-11 | LAB8 scaffold and Quartus project prepared; official resources retrieved and verified separately. | Local extraction and tool verification; control and all Lab 8 tests pending at scaffold stage. |
| 2026-12-11 | Local control unit/integration compiled; 15/15 control tests passed; actual waveform and terminal output archived. | Publish local source changes, update Quartus schematic, complete benchmarks and synthesis. |

| 2026-12-11 | Correct LAB8 integration and QSF published; RTL schematic inspected; Task 4 benchmark configuration and nine-check testbench prepared. | Run 5 us simulation, capture evidence, rerun full Quartus compilation with benchmark ROM, then Task 5. |

- [ ] Final review against manual before submission.
