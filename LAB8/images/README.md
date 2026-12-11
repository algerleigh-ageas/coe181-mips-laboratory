# Lab 8 — screenshot evidence

Original student screenshots, archived without resizing or retouching. The control waveform was already committed separately as [control_tb_waveform.webp](control_tb_waveform.webp).

| Screenshot | Description |
|---|---|
| [control_tb_terminal.webp](control_tb_terminal.webp) | Task 3: original 15/15 control test console. |
| [rtl_01_fetch_control.webp](rtl_01_fetch_control.webp) | Task 1: program counter, instruction ROM and control unit. |
| [rtl_02_control_registers.webp](rtl_02_control_registers.webp) | Task 1: control signals, register file and multiplexers. |
| [rtl_03_alu_memory.webp](rtl_03_alu_memory.webp) | Task 1: ALU and data memory. |
| [lab7_test_registers_5us.webp](lab7_test_registers_5us.webp) | Task 4: register transitions over 0–5 us; signal-name panel cropped. |
| [lab7_test_processor_5us.webp](lab7_test_processor_5us.webp) | Task 4: processor signals over 0–5 us. |
| [quartus_full_compilation.png](quartus_full_compilation.png) | Task 4: initial full compilation, 0 errors and 37 warnings, before SDC update. |
| [quartus_flow_summary.webp](quartus_flow_summary.webp) | Task 4: successful post-SDC compilation; 323 ALMs, 124 registers, 67,584 memory bits. |
| [quartus_fmax_slow_85c.webp](quartus_fmax_slow_85c.webp) | Task 4: 60.59 MHz, slow 1100 mV 85 C. |
| [quartus_fmax_slow_0c.webp](quartus_fmax_slow_0c.webp) | Task 4: 60.89 MHz, slow 1100 mV 0 C. |
| [hello_serial_hex_1us.webp](hello_serial_hex_1us.webp) | Task 5: serial data in hexadecimal and individual bits. |
| [hello_serial_ascii_1us.webp](hello_serial_ascii_1us.webp) | Task 5: ASCII serial output and write pulses. |

## Recorded results

Control unit: 15/15 checks passed. Integrated Lab 7 benchmark: 9/9 checks passed at 5 us. Hello World: 11/11 characters at both 1 us and 5 us (reported terminal results). Worst of the two supplied Fmax results: 60.59 MHz, corresponding to a minimum period of approximately 16.50 ns. Post-SDC setup/hold slack has not been verified.

Actual terminal logs: [Lab 7 benchmark](../results/lab7-test_terminal.txt), [Hello World 1 us](../results/hello_1us_terminal.txt), [Hello World 5 us](../results/hello_5us_terminal.txt). [Timing record](../results/timing_summary.md).

Still needed: labeled register snapshot at 5 us, full Hello World processor waveforms at 1 us and 5 us, Hello World console screenshot, timing slack evidence, SPIM comparison, and report/interview completion. The course specifies ModelSim; approval of the Icarus/GTKWave alternative has not been confirmed.
