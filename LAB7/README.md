# LABORATORY 7 — Single-Cycle Datapath

**ALGER LEIGH L. AGEAS**  
**COE181.1 — Computer Organization and Architecture Laboratory**

[Source files (Lab 7)](https://github.com/algerleigh-ageas/coe181-mips-laboratory/tree/lab7-to-lab9/LAB7) | [Laboratory manual](LAB7_Standalone.html) | [Laboratory checklist](../lab-to-do-list/lab7_to_do.md)

**Status (December 11, 2026):** Register file and individual components tested; processor structurally integrated; integrated simulation completed; Quartus Analysis & Synthesis succeeded; RTL schematic generated. The 33 synthesis warnings have not been individually reviewed. Full instruction execution requires the control unit in the next lab. Report submission and interview are not yet verified.

## In-Lab Tasks

### 1. Show us that your register file works!

The register file implements 32 general-purpose registers, each 32 bits wide. The two read ports operate asynchronously and independently. A write occurs only on the positive clock edge when `write_en` is asserted and `write_addr` is nonzero. Register zero always returns zero on either read port, and attempts to write it are ignored.

**Code:**

- [Final commented register file — `register_file.v`](register_file.v)
- [Register file testbench — `register_file_tb.v`](register_file_tb.v)

**Simulation commands (from LAB7):**

```powershell
iverilog -g2012 -s register_file_tb -o register_file_tb.out register_file.v register_file_tb.v
vvp register_file_tb.out
gtkwave register_file_tb.vcd
```

**Display Out — Register file waveform:**

![Register file GTKWave waveform](images/register_file_waveform.png)

The waveform shows the clock, read addresses, read outputs, write address, write data and write enable. R5 receives 25 at 15 ns and 99 at 35 ns. R9 receives 60 at 25 ns. When write enable is low, the attempted write leaves R5 unchanged. An attempted write to register zero does not change its read value. Uninitialized ordinary registers may display unknown values.

![Register file terminal test results](images/register_file_terminal.png)

All 11 automated checks passed, covering independent simultaneous reads, asynchronous read-address changes, positive-edge writes, disabled writes, register-zero protection, full-width data and preservation of other registers. The simulation finished at 75 ns with `ALL REGISTER FILE TESTS PASSED`.

### 2. Putting it All Together

The datapath is built from modular Verilog components, connected through descriptive signals in the top-level `processor` module. The program counter and adder generate the next instruction address. The instruction ROM is connected to `pc_next`, as prescribed in the manual. The instruction fields select source and destination registers, while the sign extender and ALU source MUX provide the second ALU operand. The ALU output supplies the memory address and one write-back choice. Data memory receives the second register value for stores; the write-back MUX selects either the ALU result or memory read data for the register file.

**Code:** [Final commented top-level processor — `processor.v`](processor.v)

| Student-designed module | Purpose |
|---|---|
| [`register_file.v`](register_file.v) | 32 × 32-bit register storage |
| [`pc.v`](pc.v) | 32-bit program counter with reset |
| [`adder.v`](adder.v) | Computes the next sequential address |
| [`mux2.v`](mux2.v) | Parameterized two-input selector |
| [`sign_extender.v`](sign_extender.v) | Extends a signed 16-bit immediate to 32 bits |

Instructor-provided modules: [`inst_rom.v`](inst_rom.v), [`alu.v`](alu.v), [`data_memory.v`](data_memory.v), [`async_memory.v`](async_memory.v) and [`serial_buf.v`](serial_buf.v). The supplied processor testbench is [`testbench.v`](testbench.v).

#### Individual datapath component verification

The [combined testbench](datapath_components_tb.v) verifies the program counter, adder, MUX and sign extender.

```powershell
iverilog -g2012 -s datapath_components_tb -o datapath_components_tb.out pc.v adder.v mux2.v sign_extender.v datapath_components_tb.v
vvp datapath_components_tb.out
gtkwave datapath_components_tb.vcd
```

![Datapath component waveform](images/datapath_components_waveform.png)

The PC resets to `00400000` and updates on positive clock edges. The testbench also checks the parameterized reset address `003FFFFC`. The adder and MUX respond independently of clock edges, and the sign extender preserves signed values (for example, `FFFF` becomes `FFFFFFFF`).

![Datapath component terminal results](images/datapath_components_terminal.png)

All 25 checks passed at 70 ns (`ALL DATAPATH COMPONENT TESTS PASSED (25 checks)`).

| Component | Result | Coverage |
|---|---:|---|
| PC | 10/10 | Reset, retention, clock edges, arbitrary target |
| Adder | 4/4 | Addition, continuous response, modular overflow |
| MUX | 5/5 | Both selections at 5-bit and 32-bit widths |
| Sign extender | 6/6 | Zero, positive, negative and boundary values |

#### Integrated processor configuration

| Signal or parameter | Connection / value |
|---|---|
| `pc_next` | `pc_current + 32'h4` |
| PC reset address | `32'h00400000` |
| Instruction ROM address | `pc_next` |
| `rs`, `rt`, `rd` | Instruction bits `[25:21]`, `[20:16]`, `[15:11]` |
| Immediate | Instruction bits `[15:0]`, sign-extended to 32 bits |
| Destination MUX | Selects `rt` or `rd` (5 bits) |
| ALU source MUX | Selects `read_data2` or `extended_immediate` (32 bits) |
| Data memory address | `alu_result` (32 bits) |
| Data memory write data | `read_data2` (32 bits) |
| Data memory size | `2'b11` |
| Write-back MUX | Selects `alu_result` or `memory_read_data` (32 bits) |
| Serial I/O | Directly connected to matching top-level ports |
| Memory initialization | `blank.memh` for instruction ROM and all four data memory banks |

The relative initialization path works when simulation and synthesis run from the LAB7 directory. Control wires (`reg_dst`, `reg_write`, `alu_src`, `alu_func`, `mem_read`, `mem_write`, `mem_to_reg`) are declared but not yet driven because control logic is deferred to the next lab.

#### Integrated processor simulation

```powershell
iverilog -g2012 -Wall -s testbench -o processor.out processor.v pc.v adder.v mux2.v sign_extender.v register_file.v inst_rom.v alu.v data_memory.v async_memory.v serial_buf.v testbench.v
vvp processor.out
gtkwave processor_fetch.vcd
```

**Observed terminal output (December 11, 2026):**

```text
WARNING: inst_rom.v:30: $readmemh(blank.memh): Not enough words in the file for the requested range [0:255].
WARNING: async_memory.v:44: $readmemh(blank.memh): Not enough words in the file for the requested range [0:1023].
WARNING: async_memory.v:45: $readmemh(blank.memh): Not enough words in the file for the requested range [0:1023].
WARNING: async_memory.v:46: $readmemh(blank.memh): Not enough words in the file for the requested range [0:1023].
WARNING: async_memory.v:47: $readmemh(blank.memh): Not enough words in the file for the requested range [0:1023].
VCD info: dumpfile processor_fetch.vcd opened for output.
testbench.v:20: $finish called at 500000 (1ps)
```

The simulation ran to 500 ns. The five warnings are consistent with the required empty initialization file. They do not indicate a failed simulation. The supplied testbench toggles the clock every 10 ns (20 ns period) and deasserts reset at 200 ns.

**Display Out — Integrated processor waveform:**

![Integrated processor GTKWave waveform](images/processor_waveform.png)

During reset, `pc_current` is `00400000` and `pc_next` is `00400004`. The PC changes after reset is released. The screenshot does not resolve every subsequent address. The instruction output becomes unknown after reset because Icarus Verilog reads uninitialized ROM locations; unknown instruction bits then propagate to register addresses and other datapath values. The control inputs remain undriven. This is a structural smoke test, not a demonstration of working instruction execution.

#### Quartus Analysis & Synthesis

| Setting | Value |
|---|---|
| Software | Quartus Prime Lite Edition |
| Project | `lab7` |
| Top-level entity | `processor` |
| FPGA family | Cyclone V |
| Device | `5CSEMA5F31C6` |
| Design source files | 11 synthesizable Verilog modules |

**Observed synthesis result:**

```text
Info: Quartus Prime Analysis & Synthesis was successful. 0 errors, 33 warnings
    Info: Peak virtual memory: 4826 megabytes
    Info: Processing ended: Fri Dec 11 21:21:53 2026
    Info: Elapsed time: 00:00:07
    Info: Total CPU time (on all processors): 00:00:16
```

Analysis & Synthesis completed with zero errors. The 33 warnings have not yet been individually inspected, so they are not classified as harmless. Full fitting, timing analysis and FPGA programming were not performed or verified.

### 3. Show us the schematic.

The RTL Viewer displays all ten top-level instances: the program counter, adder, instruction ROM, register file, destination MUX, sign extender, ALU source MUX, ALU, data memory and write-back MUX. The overview shows the complete hierarchy and interconnections.

**Display Out / Schematic:**

![Quartus RTL Viewer complete overview](images/rtl_overview.png)

[Open the full-resolution stitched RTL schematic](images/rtl_schematic.png)

![Stitched RTL schematic](images/rtl_schematic.png)

The close-up views below preserve the original labels and signal widths. The instruction address and datapath values are 32 bits wide, register addresses are 5 bits, the immediate input is 16 bits, the ALU function input is 6 bits, and the serial data ports are 8 bits.

**Instruction fetch:**

![PC, adder and instruction ROM](images/rtl_fetch.png)

**Register file and operand selection:**

![Register file, destination and write-back MUXes, sign extender and ALU source MUX](images/rtl_execution.png)

**ALU and memory:**

![ALU, data memory and serial I/O](images/rtl_memory.png)

Quartus displays constant-zero values on several undriven control inputs in these views; the source wires have not been replaced by hard-coded control logic. The memory size input is intentionally set to `2'h3`. The stitched image is derived from the three original close-ups; the bottom edge of the data memory block is slightly cropped in the third original. The complete overview is provided for context. No missing circuitry has been fabricated.

## Architect's Corner

**How is the length of the clock cycle determined in this design? What is the major performance inefficiency of this approach?**

In a single-cycle MIPS processor, every instruction must complete within one clock cycle. Therefore, the clock period is determined by the execution time of the slowest instruction to ensure that all instructions execute correctly. A load instruction such as `lw` typically takes longer than an arithmetic instruction such as `addu` because it also accesses data memory. Faster instructions must still use the same clock period even if their operations finish earlier. This results in wasted time and reduces the overall efficiency of the processor.

## Technical audit — December 11, 2026

A read-only review of the Lab 7 source, module interfaces, testbench results, RTL evidence and Quartus settings found no blocking error in the student-designed datapath or its structural connections. The 36 recorded component checks passed; the integrated smoke test ran to completion, and Analysis & Synthesis reported zero errors and 33 warnings. These are recorded results, not a fresh simulation or synthesis run.

- The undriven control signals and empty initialization file are intentional for Lab 7. Instruction execution is deferred to Lab 8.
- The supplied `serial_buf.v` keeps its read-enable output low even on a read-data request. This is a potential serial-input issue for later labs; the instructor-provided hardware has been preserved.
- The supplied processor testbench uses a 20 ns period (50 MHz); its frequency comment has been corrected without changing the timing.
- The relative `blank.memh` path is retained for portability. Run from the LAB7 project directory.
- The 33 synthesis warnings still require individual review. Full fitting, timing closure, formal submission and the interview remain unverified.
- For Lab 8, review the required reset value `32'h003FFFFC` before executing programs. Keep the Lab 7 baseline unchanged.

---

**Verification boundary:** The component tests, integrated simulation run, successful Analysis & Synthesis and RTL hierarchy are documented. Instruction execution, detailed synthesis-warning review, interview and formal submission remain unverified. No claim of final grading or completed processor functionality is made.
