# LAB 3 — Integer Arithmetic: To-do List

**Source:** [Official Lab 3 manual](../LAB3/COE181.1%20Computer%20Organization%20and%20Architecture%20Laboratory%20-%20Lab%203.pdf). All boxes start unchecked; existing code is not tested. Extra tests are suggested workflow checks, not separate instructor deliverables. No deadline/platform assumed.

**Lab completion status:** DONE (user-confirmed)

**Progress:** Complete (user-confirmed) | **Last worked on:** ______ | **Blockers:** ______

**Completion evidence:** The user confirmed overall laboratory completion on 2026-11-29. Individual checklist items have not been independently reviewed; their existing checkboxes are retained.

**Completion rule:** Change the lab completion status to DONE only after all instructor-required tasks and deliverables are completed and verified, including the interview where required. Optional recommendations do not block completion. An unverified lab remains NOT DONE unless the user explicitly confirms completion.

## Preparation
- [ ] Review add/sub, overflow, AND/OR/XOR/NOR, SLL/SRL/SRA, shift/add constant multiplication; inspect [LAB3 code](../LAB3/).
## Programming tasks
- [ ] Task 1: Read A,B; display A+2B-5.
- [ ] Task 2: $s1=0x12345678, $s2=0xffff9a00; predict and verify AND→$s3, OR→$s4, XOR→$s5, NOR→$s6.
- [ ] Task 3: $s1=0x87654321; predict and verify sll $s2,$s1,16; srl $s3,$s1,8; sra $s4,$s1,12.
- [ ] Task 4: Read alphabetic character, toggle upper/lower case, display; test both.
- [ ] Task 5: Read integer and bit position 0–31; display bit; test boundaries.
- [ ] Task 6: Read signed integer; display product by 24.5; test positive/negative.
- [ ] Task 7: Read unsigned integer; swap adjacent odd/even bits; verify 9 (1001) → 6 (0110).
## Verification table
| Task | Register | Instruction | Predicted hex | MARS hex |
|---|---|---|---|---|
| 2 | $s3 | and | | |
| 2 | $s4 | or | | |
| 2 | $s5 | xor | | |
| 2 | $s6 | nor | | |
| 3 | $s2 | sll 16 | | |
| 3 | $s3 | srl 8 | | |
| 3 | $s4 | sra 12 | | |
## Architect's Corner
- [ ] Explain why compiler might use shift/add (e.g. ×36) instead of mult; consider latency.
## Required report
- [ ] Predicted/observed hexadecimal tables for Tasks 2 and 3.
- [ ] Seven labeled, complete, commented .asm programs.
- [ ] Architect's Corner paragraph; no separate interview specified.

## Completion log
| Date | Completed work / evidence path | Remaining issues |
|---|---|---|
| | | |

- [ ] Final review against manual before submission.
