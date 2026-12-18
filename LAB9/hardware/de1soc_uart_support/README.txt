COE181 Lab 9 - Sprint 13.3.7, JTAG UART Hello World

Extract this ZIP to LAB9/hardware/de1soc_uart_support. Close Quartus.
Run Prepare-DE1SoC-UART.ps1 with Windows PowerShell. It targets only the
existing LAB9/hardware/de1soc_hello_uart project. It requires the verified
Stage 12 project and generated jtag_uart_system IP with the exact supplied
ports (including exported IRQ), 50 MHz clock, and 64-byte FIFOs.

The original core, checker, benchmark images, LED-only project, and official
Lab 9 project are not changed. New top: de1soc_hello_uart. Quartus project
and revision remain de1soc_hello in the separate UART directory.
The real QIP is included; the behavioral mock and testbench are simulation
only and are NOT added to the Quartus QSF. The existing QSF is backed up,
then replaced only after the mock-integrated Icarus regression passes.

The TX queue captures real serial_wren / serial_byte events, polls control
register WSPACE and holds requests until waitrequest is low. It deliberately
uses idle cycles between transactions. Overflow is sticky until reset and
forces LEDR9=1, LEDR8=0. The queue is bounded, not a general CPU backpressure
mechanism. 64 bytes is sufficient for these short benchmarks. The original
Hello checker still checks exactly 12 bytes over 1024 CPU cycles; PASS is
processor-output verification, not proof that a host terminal received it.

The mock makes UART WSPACE zero for 1500 cycles, stalls both reads and writes,
and checks held requests; then it captures accepted bytes. Testbench checks
exact Hello World + LF, no duplication, and repeated reset. It does NOT model
the proprietary JTAG transport, and is not proof of real hardware operation.
Open the project and compile only after review of the simulation results.
When programmed, start nios2-terminal before pressing and releasing KEY0;
this resets both the core and JTAG UART and starts another benchmark run.
No physical programming is performed by this package.
