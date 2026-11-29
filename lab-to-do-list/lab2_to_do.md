# LAB 2 — Introduction to MIPS Assembly Programming: To-do List

**Source:** [Official Lab 2 manual](../LAB2/COE181.1%20Computer%20Organization%20and%20Architecture%20Laboratory%20-%20Lab%202.pdf). All boxes start unchecked; existing code is not tested. Extra tests are suggested workflow checks, not separate instructor deliverables. No deadline/platform assumed.

**Lab completion status:** DONE (user-confirmed)

**Progress:** Complete (user-confirmed) | **Last worked on:** ______ | **Blockers:** ______

**Completion evidence:** The user confirmed overall laboratory completion on 2026-11-29. Individual checklist items have not been independently reviewed; their existing checkboxes are retained.

**Completion rule:** Change the lab completion status to DONE only after all instructor-required tasks and deliverables are completed and verified, including the interview where required. Optional recommendations do not block completion. An unverified lab remains NOT DONE unless the user explicitly confirms completion.

## Preparation
- [ ] Review assembly template, integer/string/character syscalls, branches and Figure 2.4. Inspect [existing LAB2 programs](../LAB2/) before reuse; six files for five tasks, so confirm mapping.
## Programming tasks
- [ ] Task 1: Modify Figure 2.4 to read integer and print double using add.
- [ ] Task 2: Add "\nRepeat [y/n]? " prompt, syscall 12, branch back to main only for 'y'; test repeat and exit.
- [ ] Task 3: Read name and print "Hello " followed by name.
- [ ] Task 4: Read a,b,c and output s=(a+b)-(c+101).
  - [ ] (a) Calculate expected s for a=5,b=10,c=-30.
  - [ ] (b) Identify instruction and destination register computing s.
  - [ ] (c) Record instruction address.
  - [ ] (d) Set breakpoint at instruction, record register in decimal and hex; distinguish pre/post execution (single-step if needed).
- [ ] Task 5: Read two integers, branch to print equal or not equal; test both cases.
## Architect's Corner
- [ ] Discuss hardware benefit of fixed 32-bit MIPS instructions vs variable-length x86 and potential memory/code-size disadvantage.
## Required report
- [ ] Complete, commented, labeled .asm code for five tasks.
- [ ] Task 4 answers (a)–(d), including screenshots or text descriptions of breakpoint register values.
- [ ] Written Architect's Corner response.
- [ ] Recommended: assemble and test each program; no separate interview specified.

## Completion log
| Date | Completed work / evidence path | Remaining issues |
|---|---|---|
| | | |

- [ ] Final review against manual before submission.
