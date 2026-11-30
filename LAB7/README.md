# Lab 7 — Single-Cycle Datapath

**Question 1:** Simulation verified. **Questions 2–3:** Pending.

[Official laboratory manual](LAB7_Standalone.html) | [Laboratory checklist](../lab-to-do-list/lab7_to_do.md)

## Question 1 — Register file

The register file contains 32 individually addressable 32-bit registers, with two independent asynchronous read ports and one positive-edge-triggered write port. Writes require an asserted write enable and a nonzero destination address. Register zero always reads as zero.

- [Register file source](register_file.v)
- [Self-checking testbench](register_file_tb.v)

### Simulation commands

```powershell
iverilog -g2012 -s register_file_tb -o register_file_tb.out register_file.v register_file_tb.v
vvp register_file_tb.out
gtkwave register_file_tb.vcd
```

### GTKWave waveform

![Register file simulation waveform](images/register_file_waveform.png)

The waveform shows both read ports, the write address and data, write enable, and clock. R5 receives 25 at 15 ns and 99 at 35 ns, R9 receives 60 at 25 ns, and an attempted write with write enable low leaves R5 unchanged. Unknown values before the first write to an ordinary register are expected.

### Terminal verification

![Icarus Verilog testbench results](images/register_file_terminal.png)

All 11 automated checks passed, including asynchronous reads, rising-edge-only writes, disabled writes, register-zero protection, the highest register address, and preservation of other registers. The simulation finished at 75 ns with the message `ALL REGISTER FILE TESTS PASSED`.

## Question 2 — Processor integration (pending)

Starter modules: `pc.v`, `mux2.v`, `adder.v`, `sign_extender.v`, `processor.v`.

Instructor-provided modules and processor testbench are still required: `inst_rom.v`, `alu.v`, `data_mem.v`, `async_memory.v`, and `serial_buf.v`. The zero-length `blank.memh` file is included.

Quartus target: Cyclone V 5CSEMA5F31C6.

## Question 3 — RTL schematic (pending)

The complete processor RTL schematic and Quartus synthesis have not yet been verified.

## Architect's Corner (pending)
