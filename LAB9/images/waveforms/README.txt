COE181 Lab 9 Task 3 - RTL waveform evidence

Source: LAB9_Task3_Evidence_20261213_134518.zip, actual regression VCDs.
36 figures and 42 selected execution cycles; each of six branches has a taken and not-taken case.
All cases were selected from regression waveforms, decoded from observed instruction bits at the pre-commit state, independently checked for arithmetic/load extension/branch/jump results or store address, size and enable; next PC checked against the actual post-edge state. Store figures show the write request, not a separately dumped RAM-cell value. The passing regression tests supply store readback evidence.
Waveforms depict settled values at VCD timestamps, not delta-cycle glitches. Hexadecimal unless single-bit, control codes (binary), or register index/shift amount (decimal). X/Z denote unknown/high-impedance. The CSV of commit signal snapshots preserves all available direct processor signals for selected cases, while the original VCDs retain deeper module internals. No new simulations were run.
