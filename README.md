# COE181.1 — Labs 7–9: Single-Cycle MIPS Processor

This is the focused working branch for the final three Computer Organization and Architecture Laboratory activities. The objective is to build **one progressively extended single-cycle MIPS processor**, not three unrelated designs. Lab 7 provides the datapath, Lab 8 adds the instruction decoder and control signals, and Lab 9 extends the processor to the remaining required ISA subset and evaluates its performance.

Source snapshot: [main at adb5476](https://github.com/algerleigh-ageas/coe181-mips-laboratory/commit/adb5476da81b998e4bdf7d71ed3f77a47c85c0fe). Original course exports, standalone manuals, source code, evidence and task trackers for Labs 7–9 are copied without modification. Other laboratory folders and general course materials remain on main.

## Repository map

| Lab | Manual (offline HTML) | Checklist | Purpose |
|---|---|---|---|
| 7 | [Manual](LAB7/LAB7_Standalone.html) | [To-do](lab-to-do-list/lab7_to_do.md) | Build and verify datapath components and interconnections |
| 8 | [Manual](LAB8/LAB8_Standalone.html) | [To-do](lab-to-do-list/lab8_to_do.md) | Add combinational control; execute basic instructions and serial output |
| 9 | [Manual](LAB9/LAB9_Standalone.html) | [To-do](lab-to-do-list/lab9_to_do.md) | Complete branch/jump, subword memory and extended ISA support; benchmark and synthesize |

The original PDF and HTML exports are retained inside each lab folder. The standalone HTML copies include the complete recovered List of Operations, Serial Port Registers and Subset of MIPS ISA worksheets. The official specifications govern; some file names and cross-references use older semester numbering.

## Current handoff (2026-12-02 snapshot)

| Stage | Observed status |
|---|---|
| Lab 7 Question 1 | Local register-file simulation documented: 11 checks passed; waveform and terminal evidence present |
| Lab 7 Question 2 components | PC, adder, mux and sign extender documented: 25 checks passed; evidence present |
| Lab 7 Question 2 integration | Latest processor.v instantiates ROM, PC, adder, register file, muxes, ALU, sign extender and data memory. The control wires are not driven yet; integrated compilation/fetch behavior is not independently verified. |
| Lab 7 Question 3 and report | RTL schematic, Quartus synthesis, interview and final report completion not verified |
| Lab 8 | No implementation in LAB8 folder at snapshot |
| Lab 9 | No implementation in LAB9 folder at snapshot |

Read [LAB7/README.md](LAB7/README.md) for component-test evidence. Its final integration paragraph predates the latest source files: inst_rom.v, alu.v, data_memory.v, async_memory.v, serial_buf.v, testbench.v and blank.memh are now present. Do not re-download or recreate these unnecessarily; inspect their actual interfaces and versions first. The lab trackers remain NOT DONE and have not been reconciled with partial progress. No tests have been rerun during branch setup.

## 1. Lab 7 — Finish the datapath

- [ ] Keep the existing register-file and component tests/evidence. Re-run if modifying these modules.
- [ ] Review processor.v against the official schematic and each module declaration. Check signal widths, destination/operand/writeback muxes, memory enable/size and serial ports.
- [ ] Preserve the instructor's synchronous instruction ROM connection to pc_next, not pc_current, and blank.memh initialization for this lab. Do not mistake an empty ROM for a runnable program.
- [ ] Compile the integrated processor using the supplied modules and testbench. Observe reset and fetch behavior. Control outputs are intentionally the next lab's responsibility; document any temporary test-only stimulus clearly and do not present unknown control values as a successful execution.
- [ ] Generate a readable Quartus RTL schematic with module names, wire names and widths, and synthesize for Cyclone V 5CSEMA5F31C6. Resolve relevant warnings.
- [ ] Prepare interview and report: commented register_file.v and processor.v, register-file testbench and waveform, RTL schematic, Architect's Corner (slowest instruction determines the single-cycle clock period).

Suggested local compile/run from LAB7 (not executed during this branch creation):

```cmd
iverilog -g2012 -s testbench -o processor_fetch.out processor.v pc.v adder.v mux2.v sign_extender.v register_file.v inst_rom.v alu.v data_memory.v async_memory.v serial_buf.v testbench.v
vvp processor_fetch.out
gtkwave processor_fetch.vcd
```

Inspect the testbench before interpreting timing: the present copy toggles clock every 10 ns (20 ns period, despite its 100 MHz comment), and ends at 500 ns. Empty memory images may yield uninitialized words. Neither condition demonstrates full instruction execution.

## 2. Lab 8 — Make the datapath execute instructions

- [ ] Preserve LAB7 as its own milestone. Copy the verified RTL and relevant testbench/support files into LAB8 before extending them; do not compile both lab versions together.
- [ ] Obtain the instructor's updated async_memory.v and actual Lab 7 test/No-Branch Hello World assets from the manual's Files links. Verify the memory initialization version; do not assume the LAB7 copy is the required updated one.
- [ ] List all control outputs; implement a combinational control module driven by instruction bits. Connect every relevant signal in processor.v, including register destination, register write, ALU source/function, memory enables and writeback selection.
- [ ] Support LW, SW, ADD, ADDI, SUB, AND, OR, NOR, XOR as specified. Use the actual provided ALU Func_in table, not a textbook ALU encoding. Assign all outputs on all paths; no x don't-care assignments.
- [ ] Create a control testbench with at least one example of every required instruction type; verify all control outputs and capture a waveform.
- [ ] Set PC reset to 32'h003FFFFC for the specified ROM/test timing; use actual .memh files and disassembly. Verify the first instruction, simulate the processor for 5 us, capture all registers and processor wires.
- [ ] Run No-Branch Hello World with matching ROM and four data-memory images; simulate 1 us, capture serial messages and all processor wires. Complete the manual's 5 us interview repetition as applicable.
- [ ] Run full synthesis/place and route; record Fmax, minimum period, total logic elements and total registers.
- [ ] Deliver the labeled control/datapath schematic, control waveform, register and serial-output evidence, synthesis statistics and Architect's Corner. See the checklist for precise tasks and interview requirements.

## 3. Lab 9 — Finish and evaluate the processor

- [ ] Copy the verified LAB8 implementation into LAB9; keep LAB7 and LAB8 snapshots intact.
- [ ] Obtain lab8-files.zip (three benchmarks) and lab8test.zip (instruction tests) using the official links. Set ROM ADDR_WIDTH(10) per the manual.
- [ ] Extend the datapath and controller to support BEQ, BNE, BLTZ, BGEZ, BLEZ, BGTZ, JUMP, JR, JAL, JALR; LB, LH, SB, SH, LBU, LHU; ADDU, ADDIU, SUBU, ANDI, ORI, XORI, LUI, SLT, SLTU, retaining the Lab 8 instructions.
- [ ] Implement next-PC selection, branch/jump targets, link writeback, subword selection and signed/unsigned extension. Use the specified store size encodings and no branch/load delay slots.
- [ ] Draw the final schematic and complete the control signal table (one row per output and instruction/group columns).
- [ ] Test every supported instruction, including taken/not-taken branches and signed/unsigned loads. Inspect internal signals per clock cycle.
- [ ] Run No Branch Hello World, Hello World with branches and Fibonacci (first ten numbers: 0,1,1,2,3,5,8,13,21,34). Save actual output and count cycles and instructions.
- [ ] Perform full Quartus synthesis/place and route; record critical path, Fmax, minimum period, total logic elements and total registers.
- [ ] Complete the performance table, interview, final schematic, control table, benchmark evidence, synthesis report and Architect's Corner.

**CPI caveat:** the manual's text reverses the standard CPI formula (cycles / dynamically executed instructions); its table also requests a static disassembly count excluding NOPs. Record both count conventions as needed and confirm the instructor's expected calculation instead of silently changing the assignment.

## Development and evidence conventions

- Icarus Verilog + vvp + GTKWave for component verification; Quartus and ModelSim for the prescribed schematic/synthesis/benchmark evidence. Confirm instructor acceptance of alternatives if needed.
- Keep combinational logic separate from clocked storage. Use named ports and descriptive signals; keep actual test results, not invented waveforms or metrics.
- Keep each lab self-contained once its implementation begins; retain milestone source files, testbenches, memory images, README and images/ evidence. Ignore generated .out, .vcd and .vvp files unless specifically needed.
- Update the corresponding checklist and completion log after verified work. A lab is DONE only after required deliverables and interview requirements are satisfied or the user confirms completion.
- Formal report: preserve the instructor's task wording, include source-file link, code, actual Display Out / waveform / schematic, written answers and Architect's Corner. The report template is maintained in the ChatGPT project.

## Git workflow (Windows CMD)

For an existing local clone, inspect working changes before switching:

```cmd
cd /d "C:\Users\Leigh\Desktop\COE181"
git status
git fetch origin
git switch --track origin/lab7-to-lab9
```

If the branch already exists locally, use git switch lab7-to-lab9 instead. To keep the full main checkout available in a separate directory, use git worktree add -b lab7-to-lab9 ..\COE181-LAB7-9 origin/lab7-to-lab9 (only if the local branch does not already exist).

Commit intended paths only; push to lab7-to-lab9. Do not merge this reduced tree wholesale into main: that would remove unrelated course files. Transfer selected lab files separately if later required. Main remains the full course archive.

## Immediate next step

Inspect the current LAB7 processor interconnections, compile the top-level with the supplied modules and testbench, and document actual fetch/reset observations. After the schematic/synthesis requirements are satisfied, extend the design in LAB8. The benchmark archives for Labs 8 and 9 are not present in this snapshot; obtain them before full program tests.
