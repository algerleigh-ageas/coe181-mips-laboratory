# LAB 7 — Single Cycle Datapath: To-do List

**Source:** [Official Lab 7 manual](../LAB7/COE181.1%20Computer%20Organization%20and%20Architecture%20Laboratory%20-%20Lab%207.pdf). All boxes start unchecked; existing code is not tested. Extra tests are suggested workflow checks, not separate instructor deliverables. No deadline/platform assumed.

**Lab completion status:** NOT DONE (completion not yet verified)

**Progress:** Not assessed | **Last worked on:** ______ | **Blockers:** ______

**Completion rule:** Change the lab completion status to DONE only after all instructor-required tasks and deliverables are completed and verified, including the interview where required. Optional recommendations do not block completion. An unverified lab remains NOT DONE in this tracker even if work exists elsewhere.

## Prerequisites and resources
- [ ] Complete LAB6 conceptual trace; read entire manual and [standalone HTML](../LAB7/LAB7_Standalone.html) including schematic and recovered ALU table.
- [ ] Group of two; create Quartus II project for Cyclone V 5CSEMA5F31C6.
- [ ] Obtain instructor's "Lab 6 modules" and blank.memh via Files links. Downloads are absent from repository at checklist creation.
- [ ] Add inst_rom.v, alu.v, data_mem.v, async_memory.v, serial_buf.v and supplied testbench.
- [ ] Use modular synthesizable RTL, exact processor port names, top-level instantiations/interconnections.
## Question 1 — Register file
- [ ] Implement register_file.v: 32×32-bit GPRs; two simultaneous asynchronous reads; positive-edge writes only if enabled; correct register zero.
- [ ] Write testbench; verify read/write, enable and zero behavior.
- [ ] Capture waveform of all register file inputs/outputs.
## Question 2 — Integration
- [ ] Implement PC register, parameterized 2-input mux, adder, sign-extender.
- [ ] PC reset value: manual recommends default 32'h00400000; LAB8 tests explicitly require 32'h003FFFFC. Verify reset/PC_next timing before subsequent lab.
- [ ] Instantiate modules in processor.v; descriptive wires with correct widths; inst_rom.addr_in connects to PC_next, not PC.
- [ ] Tie data_memory.size_in to 2'b11; route serial_* ports to same top-level ports.
- [ ] Obtain empty blank.memh; path without spaces. Set inst_rom INIT_PROGRAM and data_memory INIT_PROGRAM0–3 to blank.memh.
- [ ] Synthesize in Quartus; resolve errors and concerning warnings. Full instruction execution deferred until LAB8; rely on component testbenches.
## Question 3 — Schematic and interview
- [ ] Generate Quartus RTL schematic showing module names and wire names/widths.
- [ ] Provide copy of code; demonstrate register file waveform, integrated datapath and schematic.
- [ ] Optional: create control module stub for next lab.
## Architect's Corner
- [ ] Explain clock cycle length in relation to fastest/slowest instruction and single-cycle inefficiency.
## Required report
- [ ] Final commented register_file.v and processor.v.
- [ ] Register file testbench code and clear waveform screenshot including register zero.
- [ ] Clear Quartus RTL schematic screenshot.
- [ ] Written Architect's Corner answer.
- [ ] Recommended: retain full project and modules for LAB8.

## Completion log
| Date | Completed work / evidence path | Remaining issues |
|---|---|---|
| | | |

- [ ] Final review against manual before submission.
