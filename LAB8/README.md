# LABORATORY 8 — Single-Cycle MIPS Control

**COE181.1 — Computer Organization and Architecture Laboratory**

[Official standalone manual](LAB8_Standalone.html) | [Lab 8 checklist](../lab-to-do-list/lab8_to_do.md)

**Status (December 11, 2026):** Local workspace prepared; control module implemented and integrated locally; processor compilation reported successful; all 15 control-unit tests passed in the student's Icarus Verilog simulation. Actual GTKWave evidence and terminal output are recorded below. The local RTL changes have not yet been pushed. Updated RTL schematic, full processor benchmarks, synthesis/timing, submission and interview remain pending.

## Workspace

The ten existing datapath source files, processor testbench, empty initialization file and Quartus project configuration are copied byte-for-byte from LAB7 at commit `7b85f6e565fe127baae0ce06aaf93b76a61a0da8`. The project file is named `lab8.qpf`; the revision and top-level entity are still `processor`, target Cyclone V 5CSEMA5F31C6. LAB7 remains unchanged.

### Required instructor resources (local only)

The public repository does not include the updated instructor memory module or benchmark data because public redistribution permissions were not verified. The original files were retrieved and inspected; place them in the following paths, or extract the prepared instructor-resources ZIP into LAB8:

- [Updated async_memory.v](https://drive.google.com/file/d/1FeKzB63fjwsFen11XBT--eH6yU6es5hM/view?usp=sharing) → `async_memory.v`
- [Lab 7 Test](https://drive.google.com/file/d/1G4G4bl_uSOISLC_SdxSUoaa9Akb0QqKh/view?usp=sharing) → `benchmarks/lab7-test/`
- [No-Branch Hello World](https://drive.google.com/file/d/1G4GvW6bwpPhFop-S3CGntJyCV5GymdK3/view?usp=sharing) → `benchmarks/nbhelloworld/`

Each benchmark has seven original files; its four RAM initialization files are intentionally empty. The updated memory source initializes all four byte banks to 8'hAD before loading the initialization files. These paths are excluded from Git staging by the local .gitignore. The Quartus project requires the local updated memory module before compilation.

## In-Lab Tasks

### Task 1 — Control module and schematic

The student created a combinational `control.v` with a 32-bit instruction input and seven control outputs (`reg_dst`, `reg_write`, `alu_src`, `alu_func` [6 bits], `mem_read`, `mem_write`, `mem_to_reg`), connected it to the local `processor.v`, and compiled the integrated processor using Icarus Verilog. The reported compilation had no errors, only missing timescale warnings. The source files and updated Quartus RTL schematic are still pending publication.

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

### Next — RTL schematic and processor benchmark

Before benchmark execution, override the PC reset parameter to 32'h003FFFFC in LAB8, configure the ROM and four RAM initialization paths, and adjust the testbench duration. The copied 500 ns testbench and original PC reset are intentionally unchanged. Review timing constraints and warnings during full compilation; ModelSim or instructor-approved alternative evidence is still required.

No full-processor benchmark or new Quartus synthesis/timing results are claimed. The instructor-provided resources remain local-only; the student confirmed extraction and all benchmark filenames.
