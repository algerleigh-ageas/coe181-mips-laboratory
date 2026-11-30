# Lab 7 — Starter workspace

This is an intentionally incomplete scaffold, not a solution or verified processor.
Official reference: [Lab 7 standalone manual](LAB7_Standalone.html).
Progress tracker: [Lab 7 to-do list](../lab-to-do-list/lab7_to_do.md).

## Current sprint — Question 1

Edit only register_file.v and register_file_tb.v. The register file has
32 32-bit registers, two asynchronous reads, one positive-edge enabled
write port, and an immutable zero register. Other module shells are for later.

From PowerShell in LAB7, after implementing the TODOs:

```powershell
iverilog -g2012 -s register_file_tb -o register_file_tb.out register_file.v register_file_tb.v
vvp register_file_tb.out
gtkwave register_file_tb.vcd
```

The starter testbench only initializes the inputs, runs a clock, and creates
a VCD. It does not verify functionality yet. Unwritten nonzero registers may
read X in simulation; do not assume they have been reset.

## Question 2 — later

Student-authored shells: pc.v, mux2.v, adder.v, sign_extender.v, processor.v.
Only processor's port names are specified by the manual; other interfaces
are chosen starter conventions and may be revised before integration.

Instructor-provided files still required (not included in the available
repository or supplementary ZIP):
- inst_rom.v
- alu.v
- data_mem.v (module data_memory)
- async_memory.v
- serial_buf.v
- supplied processor testbench

Obtain original copies from the course manual's processor components / Lab 6
modules link. Do not substitute empty RTL files for these components.
blank.memh is deliberately zero bytes, as required by the manual.

Quartus target: Cyclone V 5CSEMA5F31C6. Create the Quartus project during
Question 2; generate the RTL schematic during Question 3. No FPGA synthesis
or simulation pass is claimed by this scaffold.
