# LABORATORY 8 — Single-Cycle MIPS Control

**COE181.1 — Computer Organization and Architecture Laboratory**

[Official standalone manual](LAB8_Standalone.html) | [Lab 8 checklist](../lab-to-do-list/lab8_to_do.md)

**Status:** Control implementation, 15/15 local control tests and RTL schematic inspection completed. The control source, processor integration and Quartus configuration are committed. Task 4 benchmark configuration and self-checking testbench prepared; integrated simulation, final synthesis/timing, Task 5, report and interview pending.

## Workspace

The LAB8 scaffold was initially copied from LAB7 at commit `7b85f6e565fe127baae0ce06aaf93b76a61a0da8`. The project file is named `lab8.qpf`; the revision and top-level entity are still `processor`, target Cyclone V 5CSEMA5F31C6. LAB7 remains unchanged.

### Required instructor resources (local only)

The public repository does not include the updated instructor memory module or benchmark data because public redistribution permissions were not verified. The original files were retrieved and inspected; place them in the following paths, or extract the prepared instructor-resources ZIP into LAB8:

- [Updated async_memory.v](https://drive.google.com/file/d/1FeKzB63fjwsFen11XBT--eH6yU6es5hM/view?usp=sharing) → `async_memory.v`
- [Lab 7 Test](https://drive.google.com/file/d/1G4G4bl_uSOISLC_SdxSUoaa9Akb0QqKh/view?usp=sharing) → `benchmarks/lab7-test/`
- [No-Branch Hello World](https://drive.google.com/file/d/1G4GvW6bwpPhFop-S3CGntJyCV5GymdK3/view?usp=sharing) → `benchmarks/nbhelloworld/`

Each benchmark has seven original files; its four RAM initialization files are intentionally empty. The updated memory source initializes all four byte banks to 8'hAD before loading the initialization files. These paths are excluded from Git staging by the local .gitignore. The Quartus project requires the local updated memory module before compilation.

## In-Lab Tasks

### Task 1 — Control module and schematic

The student created a combinational `control.v` with a 32-bit instruction input and seven control outputs (`reg_dst`, `reg_write`, `alu_src`, `alu_func` [6 bits], `mem_read`, `mem_write`, `mem_to_reg`), connected it to LAB8/processor.v, and committed the RTL and testbench. The correct integration was verified against the remote source after an earlier accidental LAB7 edit was restored. Quartus Analysis & Synthesis with blank instruction memory reported 0 errors and 174 warnings; substantial logic was optimized away, so these are not final utilization/timing results. Three local RTL Viewer screenshots show the control block and its seven connections; screenshot publication is pending.

### Task 2 — Instruction decoding

The locally reviewed controller uses `always @(*)`, opcode and R-type function decoding, and definite default outputs to disable writes on unsupported instructions. All nine required instructions are covered in the test results below.

### Task 3 — Control module verification

**Display Out — GTKWave waveform (actual student screenshot):**

![Control unit verification waveform](images/control_tb_waveform.webp)

The waveform contains the 32-bit instruction and all seven control outputs. Each test applies an instruction for 10 ns. The ALU function is displayed in hexadecimal (e.g., `20` = binary `100000`). The full simulation ran for 150 ns.

**Terminal output:** [Full actual/expected signal results](results/control_tb_terminal.txt).

| Coverage | Passed | Failed |
|---|---:|---:|
| ADD, ADDI, SUB, AND, OR, NOR, XOR, LW, SW | 9 | 0 |
| Safe behavior: NOP, BEQ, ADDU | 3 | 0 |
| Repeated transitions: LW, SW, ADD | 3 | 0 |
| **Total** | **15** | **0** |

The terminal log records `ALL TESTS PASSED` and `$finish` at 150000 ps (150 ns). Each test checks all seven outputs against definite expected values; the case-equality comparison detects X/Z mismatches at the sampled times. These are the student's actual results, not a fresh simulation performed on the remote repository. The `Function` label in the original output prints bits [5:0] of every instruction; for I-type instructions those bits are part of the immediate, not an R-type function field.

Commands used locally in LAB8:

```powershell
iverilog -g2012 -Wall -s control_tb -o control_tb.out control.v control_tb.v
vvp control_tb.out
gtkwave control_tb.vcd
```

### Task 4 — Integrated Lab 7 benchmark (prepared, not yet run)

The processor already uses PC reset `32'h003FFFFC`, the supplied Lab 7 ROM and the four matching RAM initialization paths. The Quartus project includes `control.v`. These user-pushed configurations are preserved. The new `testbench.v` runs for 5 us with a 50 MHz clock and reset released at 200 ns. It traces the 224 defined instructions, dumps all processor signals and individual architectural register views to `lab7-test.vcd`, checks the first fetch and first R[10] write, displays all 32 final registers, and checks six independently derived final values. The supplied ROM and disassembly agree for all 224 instructions. No simulation was executed for this revision because a Verilog simulator is not available in the preparation environment.

| Check | Expected hex |
|---|---|
| First PC | 00400000 |
| First instruction | 200A4000 |
| First R[10] write | 00004000 |
| Final R[10] | 00000000 |
| Final R[11] | 1AB00003 |
| Final R[12] | 0DEC0DED |
| Final R[13] | C0DE0ACE |
| Final R[14] | 00000000 |
| Final R[20] | 20000000 |

Unwritten registers may be unknown (`xxxxxxxx`); the physical array element zero is not initialized, but architectural R[0] is hardwired to zero in the read logic. The last 32 ROM words are unspecified; the control defaults disable side effects on unknown opcodes. At 5 us the PC has not wrapped around the 256-word ROM. Icarus may warn about incomplete initialization files. Do not mistake these warnings for a verified successful test; inspect the nine checks and the waveform.

Run from LAB8 in PowerShell:

```powershell
iverilog -g2012 -Wall -s testbench -o processor.out processor.v control.v pc.v adder.v mux2.v sign_extender.v register_file.v inst_rom.v alu.v data_memory.v async_memory.v serial_buf.v testbench.v
vvp processor.out | Tee-Object -FilePath results/lab7-test_terminal.txt
gtkwave lab7-test.vcd
```

The expected summary is 9 passed, 0 failed. Capture all processor wires and register values; use Quartus full compilation and review timing constraints and optimization warnings before recording Fmax, minimum period and resources. ModelSim or instructor-approved alternative evidence is still required. The local instructor resources are not published. Task 5 remains pending; this testbench is specifically for the Lab 7 benchmark.
