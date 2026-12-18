LAB9 Sprint 13.4 - Fibonacci UART + HEX hardware demonstration

Close Quartus and stop nios2-terminal with Ctrl+C. Extract to
LAB9/hardware/de1soc_fib_hex_support and run Prepare-DE1SoC-Fib.ps1.
The new target is LAB9/hardware/de1soc_fib_hex_uart/de1soc_fib.qpf.
Requires the working de1soc_hello_uart project with generated JTAG UART IP,
the original LAB9/benchmarks/fib files, and Icarus Verilog/vvp on PATH.
Existing projects are not overwritten. No instructor memory images or
vendor IP are distributed in the ZIP. The installer checks core, image
and UART-controller hashes, copies the generated IP, and runs simulation
before installing the new QPF/QSF. It does not compile or program Quartus.

Expected serial output: S\n0\n1\n1\n2\n3\n5\n8\n13\n21\n34\nE\n
Source: prior actual Fibonacci simulation serial.hex (27 bytes).
Existing checker verifies the output within 8192 cycles (163.84 us at
50 MHz). LEDR8 indicates PASS, LEDR9 FAIL including queue or parser error;
LEDR[7:0] holds final byte 0x0A. UART sends actual bytes, independently
of the display replay. The mock tests stalls; real JTAG must be tested.

fib_hex_display captures decimal lines between S and E markers, one
packed BCD entry per line, up to six digits per entry. It requires ten
numbers and a successful output checker before displaying. No Fibonacci
values are hardcoded in the display module. The expected sequence in the
checker/testbench is used only for verification. HEX0 is the units digit,
HEX1 the tens digit; unused leading digits are blank. The hardware timer
holds each entry for 50,000,000 cycles (one second at 50 MHz), advances
once through the captured list and holds the final entry until KEY0.
The CPU clock remains 50 MHz throughout. Reset clears all displayed state.
The simulation uses 2000-cycle display intervals to shorten the test.

All 42 HEX pins plus the original 12 board pins are assigned, 54 unique
locations and 54 I/O standards. Active-low segments and pin mappings:
Terasic DE1-SoC User Manual, section 3.6.2, Table 3-9 (June 11, 2014),
https://www.mouser.com/datasheet/2/598/Terasic_DE1-SoC_User_manual_0C0D-531691.pdf
Cross-checked against https://fpgacademy.org/Downloads/DE1_SoC_User_Manual.pdf
Table 3-9. See expected_pins.csv for post-fit verification. Default
output drive and slew settings are retained, as in the LED-only build.

The integrated bench includes 24 checks: original ten UART checks, blank
reset display, ten captured numbers, ten actual segment patterns, final
hold and reset clearing. It also asserts the accelerated display interval
between successive full dwell periods. Actual Verilog execution and
Quartus timing/fit/pin verification are pending on the user's PC. An
independent Python check validated captured stream, BCD conversion and
active-low segment patterns; it is not a substitute for RTL simulation.
Stop for review after preparation. On failure preserve logs and target.
