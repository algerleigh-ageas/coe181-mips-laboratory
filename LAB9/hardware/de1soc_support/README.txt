LAB9 — DE1-SoC first hardware demonstration (branched Hello World)

Install package into LAB9/hardware/de1soc_support, then execute from LAB9:
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\hardware\de1soc_support\Prepare-DE1SoC-Hello.ps1"

The script verifies the 14 original RTL hashes against the passed application
run (20261212_215304_4d1eb558), and verifies the five original hello_world
memory image hashes against the instructor archive. It copies them into a new
ignored hardware/de1soc_hello project. The local alias benchmarks/lab7-test
contains byte-for-byte hello_world images so processor.v needs no edits.
Do not publish the generated directory or instructor images.

Board top: de1soc_hello; device: 5CSEMA5F31C6; clock: 50 MHz.
Pin assignments: DE1-SoC User Manual clock/push-button/LED tables.
CLOCK_50 AF14; KEY0_N AA14; LEDR[0..9] V16 W16 V17 V18 W17 W19 Y19 W20 W21 Y21.
All configured 3.3-V LVTTL; unused pins input tri-stated.
Reference: https://manualzz.com/doc/o/1chmdz/terasic-de1-soc-development-board-user-manual-%3Ci%3Eusing-the-de1-soc-board%3C-i%3E

KEY0 pressed: reset; release: run. Hold reset long enough for clocked reset.
LEDR[7:0]: last serial byte (0A on success); LEDR[8]: PASS; LEDR[9]: FAIL.
At 50 MHz the checker observes a 1024-cycle (20.48 us) window following reset,
then asserts PASS only for exactly 12 correct bytes (Hello World plus LF).
Wrong, missing or excess bytes latch FAIL; extra bytes after PASS also fail.
The physical processor still runs its original terminal idle loop.
This is an output-only verification, not a UART or full CPU hardware proof.

First run the 12-check integrated and negative-case RTL simulation. Stop for
review. Only then compile de1soc_hello.qpf and review timing and pin warnings
before loading the new .sof. Do not program the old processor.sof.

The core-only Lab 9 project, results, and previous labs are unchanged. Wrapper
synthesis and actual board operation remain to be verified. The clock-only
SDC is appropriate for the internal clock analysis, but does not constitute
full external I/O timing signoff. The push-button reset is synchronized on
release; human-operated reset and LED outputs are not synchronous external
interfaces. No serial receive implementation is added.
