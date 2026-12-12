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

## Current handoff (2026-12-12)

| Stage | Observed status |
|---|---|
| Lab 7 | Component tests (11 + 25 checks), integration smoke test, schematic and preliminary synthesis documented; formal submission/interview unconfirmed. |
| Lab 8 | All required control types implemented; 15/15 control checks, 9/9 integrated benchmark checks, Hello World 11/11 characters at both 1 us and 5 us. Quartus full compilation succeeded; 323 ALMs, 124 registers; lower of two reported Fmax results 60.59 MHz. All functional screenshots archived; internal-clock timing passes at 50 MHz; QtSPIM prints H as expected. Final report/interview and alternative simulator approval pending. |
| Lab 9 | Manual/checklist present; implementation not started. |

See [LAB7 evidence](LAB7/README.md), [LAB8 evidence and reproduction commands](LAB8/README.md), and [LAB8 checklist](lab-to-do-list/lab8_to_do.md). No new simulations were performed during this documentation reconciliation.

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

- [x] Preserve LAB7 and prepare isolated LAB8 RTL with nine required instruction decodes.
- [x] Obtain instructor resources locally; see LAB8 README for original links and expected paths.
- [x] Verify all seven control signals, 15/15 checks; archive schematic and waveform.
- [x] Run Lab 7 benchmark for 5 us, 9/9 checks, and Hello World at 1 and 5 us, 11/11 bytes each.
- [x] Run Quartus full compilation; archive Fmax and resource evidence, clock constraint, and actual terminal logs.
- [x] Archive ordered register screenshot, full Hello World waveforms and console, multicorner timing and actual QtSPIM comparison.
- [ ] Complete final report and interview; confirm simulator acceptance.

The [LAB8 README](LAB8/README.md) contains exact compile commands, known limitations and all evidence links. Use either processor.v or processor_hello.v, never both in one compile; both declare module processor. Keep the verified RTL baseline intact.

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
- Keep each lab self-contained once its implementation begins; retain milestone source files, testbenches, authorized memory images or documented local-only resource paths, README and images/ evidence. Ignore generated .out, .vcd and .vvp files unless specifically needed.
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

Finish the LAB8 report and interview listed in the [Lab 8 checklist](lab-to-do-list/lab8_to_do.md). Confirm the final report/interview requirements, then extend the preserved LAB8 baseline in LAB9. The instructor's local-only assets must be obtained before running the corresponding programs.
