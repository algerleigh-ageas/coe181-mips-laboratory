# Task 4 — Quartus synthesis and timing record

Source: student-provided Quartus Prime 25.1std.0 Lite Edition compilation screenshots. Target: Cyclone V 5CSEMA5F31C6. Lab 7 benchmark configuration (processor.v). Final reported flow completed 2026-12-12 00:41:41 local time.

| Metric | Recorded value |
|---|---:|
| Full compilation (post-SDC flow summary) | Successful |
| Logic utilization | 323 / 32,070 ALMs (1% as displayed) |
| Total registers | 124 |
| Block memory bits | 67,584 / 4,065,280 (2% as displayed) |
| Total pins | 22 / 457 |
| DSP blocks | 0 |
| Clock constraint | 20.000 ns (50 MHz) |
| Slow 1100 mV 85 C Fmax / restricted Fmax | 60.59 / 60.59 MHz |
| Slow 1100 mV 0 C Fmax / restricted Fmax | 60.89 / 60.89 MHz |

Minimum period from the lower of the two supplied Fmax results: 1000 / 60.59 = 16.5044 ns, approximately 16.50 ns. The 50 MHz target is below both reported Fmax values, but this does not establish timing closure. ALMs are the Cyclone V logic utilization unit; do not describe them as a separate count of traditional logic elements.

Evidence:

- [Flow summary](../images/quartus_flow_summary.webp)
- [85 C Fmax](../images/quartus_fmax_slow_85c.webp)
- [0 C Fmax](../images/quartus_fmax_slow_0c.webp)
- [Earlier pre-SDC full compilation](../images/quartus_full_compilation.png): 0 errors, 37 warnings. This count must not be attributed to the post-SDC run.

The SDC file defines the internal clock only. Remaining setup/hold slack, all applicable timing corners, unconstrained external I/O and any other reported violations need review. The red Timing Analyzer label is not proof of a particular violation without the reports. No board programming is required by the Lab 8 manual. No fresh Quartus run was performed for this record.
