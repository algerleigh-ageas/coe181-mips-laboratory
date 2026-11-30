# Lab 7 — Single-Cycle Datapath

**Question 1:** Simulation verified. **Question 2:** Individual datapath components simulation verified; processor integration pending. **Question 3:** Pending.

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

## Question 2 — Datapath components and processor integration

Implemented components: [PC](pc.v), [adder](adder.v), [parameterized MUX](mux2.v), and [sign extender](sign_extender.v). The [combined self-checking testbench](datapath_components_tb.v) verifies all four components.

### Simulation commands

```powershell
iverilog -g2012 -s datapath_components_tb -o datapath_components_tb.out pc.v adder.v mux2.v sign_extender.v datapath_components_tb.v
vvp datapath_components_tb.out
gtkwave datapath_components_tb.vcd
```

### GTKWave waveform

![Datapath components simulation waveform](images/datapath_components_waveform.png)

The PC resets to `00400000` on the first rising edge, updates to `00400004` and then `00400020`, and resets on a subsequent rising edge. The parameterized PC also demonstrates reset to `003FFFFC`. The adder and MUX respond to input and select changes independently of rising edges; the sign extender preserves the signed immediate, including `FFFF` becoming `FFFFFFFF`. Unknown PC values before the first reset edge are expected.

### Terminal verification

![Datapath components testbench results](images/datapath_components_terminal.png)

All 25 checks passed in the student's local Icarus Verilog simulation, which finished at 70 ns with `ALL DATAPATH COMPONENT TESTS PASSED (25 checks)`.

| Component | Checks passed | Coverage |
|---|---:|---|
| PC | 10/10 | Default and custom reset addresses, retention, clock edges, arbitrary target, synchronous reset |
| Adder | 4/4 | Addition, continuous response, modular overflow |
| MUX | 5/5 | Both selections at 5-bit and 32-bit widths, full-width data |
| Sign extender | 6/6 | Zero, +5, +32767, -32768, -5, -1 |

### Processor integration (pending)

The [processor top-level](processor.v) remains a skeleton. Instructor-provided modules and processor testbench are still required: `inst_rom.v`, `alu.v`, `data_mem.v`, `async_memory.v`, and `serial_buf.v`. The zero-length `blank.memh` file is included.

Quartus target: Cyclone V 5CSEMA5F31C6.

## Question 3 — RTL schematic (pending)

The complete processor RTL schematic and Quartus synthesis have not yet been verified.

## Architect's Corner (pending)
