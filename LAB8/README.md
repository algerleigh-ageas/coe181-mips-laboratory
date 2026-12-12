# LABORATORY 8 — Single-Cycle MIPS Control

**COE181.1 — Computer Organization and Architecture Laboratory**

[Official standalone manual](LAB8_Standalone.html) | [Lab 8 checklist](../lab-to-do-list/lab8_to_do.md) | [Screenshot evidence](images/README.md) | [Architect's Corner](architects_corner.md)

**Status (2026-12-12):** Required controller implemented; local control tests 15/15, Lab 7 benchmark checks 9/9, and No-Branch Hello World 11/11 characters at both 1 and 5 us. Full Quartus compilation and Fmax/resource screenshots are recorded. All benchmark source/configuration files and terminal logs used by the student are committed, except instructor resources deliberately kept local. All functional screenshots, multicorner internal-clock timing results and actual QtSPIM comparison are archived. Remaining: final report, interview, confirmation of group requirement and instructor acceptance of alternative simulation tools. External I/O constraints remain unverified. Do not mark the lab DONE yet.

## Workspace and instructor resources

The LAB8 scaffold was initially copied from LAB7 at commit `7b85f6e565fe127baae0ce06aaf93b76a61a0da8`. LAB7 and LAB9 milestone directories are unchanged. Open `lab8.qpf`; revision/top-level entity: `processor`; Cyclone V device: 5CSEMA5F31C6. The public repository intentionally excludes instructor memory source and benchmark images because redistribution permissions were not verified. Obtain these from the course links:

- [Updated async_memory.v](https://drive.google.com/file/d/1FeKzB63fjwsFen11XBT--eH6yU6es5hM/view?usp=sharing) → `async_memory.v`
- [Lab 7 Test](https://drive.google.com/file/d/1G4G4bl_uSOISLC_SdxSUoaa9Akb0QqKh/view?usp=sharing) → `benchmarks/lab7-test/`
- [No-Branch Hello World](https://drive.google.com/file/d/1G4GvW6bwpPhFop-S3CGntJyCV5GymdK3/view?usp=sharing) → `benchmarks/nbhelloworld/`

Each benchmark contains a ROM image, four intentionally empty RAM images, a disassembly and a SPIM assembly file. The updated instructor memory source initializes byte banks to 8'hAD before loading RAM images. A clean checkout needs these local resources before either simulation or Quartus compilation. Use the updated instructor copy, not the older LAB7 memory file. Paths are relative to LAB8.

**Important:** `processor.v` and `processor_hello.v` both declare module `processor`; they are separate benchmark configurations and differ only in their five memory-image paths. Compile exactly one at a time using the explicit commands below, not a wildcard such as `*.v`. Quartus uses only `processor.v` (Lab 7 benchmark). The tested configurations are intentionally preserved.

## Task 1 — Control module and schematic

The combinational controller has a 32-bit instruction input and seven outputs. Its integration into the datapath is visible in the three archived RTL Viewer screenshots:

![Instruction fetch and control](images/rtl_01_fetch_control.webp)

![Control, registers and multiplexers](images/rtl_02_control_registers.webp)

![ALU and data memory](images/rtl_03_alu_memory.webp)

## Task 2 — Instruction decoding

The controller decodes the opcode and, for R-type instructions, the function field. All outputs have definite defaults, and unsupported instructions disable register and memory writes.

| Instruction | reg_dst | reg_write | alu_src | alu_func (binary) | mem_read | mem_write | mem_to_reg |
|---|---:|---:|---:|---|---:|---:|---:|
| ADD | 1 | 1 | 0 | 100000 | 0 | 0 | 0 |
| SUB | 1 | 1 | 0 | 100010 | 0 | 0 | 0 |
| AND | 1 | 1 | 0 | 100100 | 0 | 0 | 0 |
| OR | 1 | 1 | 0 | 100101 | 0 | 0 | 0 |
| XOR | 1 | 1 | 0 | 100110 | 0 | 0 | 0 |
| NOR | 1 | 1 | 0 | 100111 | 0 | 0 | 0 |
| ADDI | 0 | 1 | 1 | 100000 | 0 | 0 | 0 |
| LW | 0 | 1 | 1 | 100000 | 1 | 0 | 1 |
| SW | 0 | 0 | 1 | 100000 | 0 | 1 | 0 |

## Task 3 — Control verification

![Control waveform](images/control_tb_waveform.webp)

[Actual terminal log](results/control_tb_terminal.txt) | [Console screenshot](images/control_tb_terminal.webp)

15/15 checks passed (nine required instruction types, three unsupported encodings, three repeated transitions), with zero failures at 150 ns. All seven control outputs were checked with case equality. The ALU function is hexadecimal in GTKWave. The terminal's Function label displays bits [5:0], which are part of the immediate for I-type instructions.

Run locally from LAB8:

```powershell
iverilog -g2012 -Wall -s control_tb -o control_tb.out control.v control_tb.v
if ($LASTEXITCODE -ne 0) { throw "Control compilation failed" }
vvp control_tb.out
gtkwave control_tb.vcd
```

## Task 4 — Integrated Lab 7 benchmark

[Actual 5 us terminal log](results/lab7-test_terminal.txt) | [All processor signals](images/lab7_test_processor_5us.webp) | [All 32 registers at 5 us (R0–R31 top to bottom)](images/lab7_test_registers_ordered_5us.webp)

The PC resets to 003FFFFC and ROM fetches pc_next. Clock period: 20 ns; reset released at 200 ns. The supplied local run traces 224 defined instructions at addresses 00400000–0040037C. The first instruction is ADDI t2,zero,16384; the log confirms that R10 receives 00004000 at the first write. All nine automatic checks passed at 5 us.

| Check | Expected | Actual |
|---|---|---|
| First PC | 00400000 | 00400000 |
| First instruction | 200A4000 | 200A4000 |
| First R10 write | 00004000 | 00004000 |
| Final R10 | 00000000 | 00000000 |
| Final R11 | 1AB00003 | 1AB00003 |
| Final R12 | 0DEC0DED | 0DEC0DED |
| Final R13 | C0DE0ACE | C0DE0ACE |
| Final R14 | 00000000 | 00000000 |
| Final R20 | 20000000 | 20000000 |

The log also displays all 32 architectural registers. R0 is hardwired to zero at the read ports; the physical array entry is not initialized. The remaining 25 registers are unwritten (xxxxxxxx). Four RAM readmemh warnings reflect intentionally empty input images. After the defined program the ROM can return unknown instructions; controller defaults prevent writes in this simulation. The integrated benchmark does not exercise AND; its decoding is covered by Task 3. The replacement register waveform shows all 32 values in R0–R31 order from top to bottom, as confirmed by the student; GTKWave displays the same leaf signal name value[31:0] for each row. The terminal log identifies each register explicitly.

```powershell
iverilog -g2012 -Wall -s testbench -o processor.out processor.v control.v pc.v adder.v mux2.v sign_extender.v register_file.v inst_rom.v alu.v data_memory.v async_memory.v serial_buf.v testbench.v
if ($LASTEXITCODE -ne 0) { throw "Processor compilation failed" }
vvp processor.out | Tee-Object -FilePath results/lab7-test_terminal.txt
if ($LASTEXITCODE -ne 0) { throw "Lab 7 benchmark failed" }
gtkwave lab7-test.vcd
```

### Quartus results

[Timing and synthesis record](results/timing_summary.md)

The initial blank-ROM synthesis (174 warnings) is not the resource baseline. The initial loaded-program full compile reported 0 errors and 37 warnings before the SDC update. The successful post-SDC compilation reports 323 ALMs, 124 registers and 67,584 block-memory bits. The 50 MHz clock constraint is committed in processor.sdc and registered in processor.qsf. The lower of the two supplied Fmax values is 60.59 MHz (16.50 ns reciprocal period). The multicorner summary reports worst-case setup +1.748 ns, hold +0.241 ns and minimum pulse width +8.782 ns, with zero TNS. The slow 85 C model reports setup +1.748 ns and hold +0.519 ns. All reported internal-clock timing checks pass at 50 MHz. External I/O constraints remain unverified; no claim of full design timing closure or physical board execution is made.

## Task 5 — No-Branch Hello World

[Actual 1 us terminal log](results/hello_1us_terminal.txt) | [Actual 5 us terminal log](results/hello_5us_terminal.txt)

![Serial output in ASCII with write pulses](images/hello_serial_ascii_1us.webp)

Both runs produced the exact string Hello World (11/11 characters, PASS). The first character was observed at 370 ns and the last at 770 ns, with 40 ns between observed bytes. The testbench holds serial_ready_in high, as prescribed for the simulated fast serial link. The program does not poll Write Ready; the course manual explains why this can lose characters on real hardware and why SPIM may print only the first character. The student also ran the original assembly in QtSPIM 9.1.24 with mapped I/O enabled, delayed branches/loads disabled, exception handler disabled and start address 0x00400000. The actual console displayed only H, matching the manual's prediction.

```powershell
iverilog -g2012 -Wall -s hello_tb -o hello.out processor_hello.v control.v pc.v adder.v mux2.v sign_extender.v register_file.v inst_rom.v alu.v data_memory.v async_memory.v serial_buf.v hello_tb.v
if ($LASTEXITCODE -ne 0) { throw "Hello World compilation failed" }
vvp hello.out +duration=1000 | Tee-Object -FilePath results/hello_1us_terminal.txt
if ($LASTEXITCODE -ne 0) { throw "Hello World 1 us failed" }
vvp hello.out +duration=5000 | Tee-Object -FilePath results/hello_5us_terminal.txt
if ($LASTEXITCODE -ne 0) { throw "Hello World 5 us failed" }
gtkwave hello_1us.vcd
gtkwave hello_5us.vcd
```

### Display Out and SPIM comparison

[Full processor waveform at 1 us](images/hello_processor_1us.webp) | [Full processor waveform at 5 us](images/hello_processor_5us.webp) | [1 us console screenshot](images/hello_terminal_1us.webp)

| Simulator | Actual output | Characters |
|---|---|---:|
| Verilog / Icarus, 1 us | Hello World | 11/11 |
| Verilog / Icarus, 5 us | Hello World | 11/11 |
| QtSPIM 9.1.24 | H | 1/11 |

![Actual QtSPIM console showing H](images/spim_hello_console.webp)

The assembly writes each byte to 0xFFFF000C without polling the Write Ready register at 0xFFFF0008. The Verilog testbench assumes an always-ready serial link; SPIM models transmitter delay, so subsequent writes while busy are lost. This comparison is not a physical UART throughput measurement. No assembly changes were needed.

## Known limitations and handoff to LAB9

- The inherited instructor serial_buf.v assigns read_en <= 1'b0 both by default and on a Read Data access. Therefore serial_rden_out never asserts. This does not invalidate the output-only Hello World test, but needs review and an input-handshake test before changing the module for future use. The write path also assumes the host is ready; this benchmark is not a general backpressure test. The instructor source is preserved to keep the recorded synthesis and simulation evidence tied to the same RTL.
- Branches, jumps, subword operations and overflow exceptions are outside the implemented Lab 8 subset. Uninitialized registers and post-program fetches are not evidence of hardware reset values.
- The instructor specifies ModelSim; the actual evidence was obtained using Icarus Verilog and GTKWave. Approval of alternatives, final report and interview are not confirmed.
- This reconciliation reviewed existing repository source and student-produced logs/screenshots. No new simulation or Quartus compilation was run, and no existing RTL, timing configuration, screenshots or logs were modified.
