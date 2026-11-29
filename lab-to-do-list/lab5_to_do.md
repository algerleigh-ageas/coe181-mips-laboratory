# LAB 5 — Integer Multiplication and Division: To-do List

**Source:** [Official Lab 5 manual](../LAB5/COE181.1%20Computer%20Organization%20and%20Architecture%20Laboratory%20-%20Lab%205.pdf). All boxes start unchecked; existing code is not tested. Extra tests are suggested workflow checks, not separate instructor deliverables. No deadline/platform assumed.

**Lab completion status:** DONE (user-confirmed)

**Progress:** Complete (user-confirmed) | **Last worked on:** ______ | **Blockers:** ______

**Completion evidence:** The user confirmed overall laboratory completion on 2026-11-29. Individual checklist items have not been independently reviewed; their existing checkboxes are retained.

**Completion rule:** Change the lab completion status to DONE only after all instructor-required tasks and deliverables are completed and verified, including the interview where required. Optional recommendations do not block completion. An unverified lab remains NOT DONE unless the user explicitly confirms completion.

## Preparation
- [ ] Review HI/LO, mult/multu, div/divu, mul, string-to-integer and integer-to-string examples; inspect [LAB5 code](../LAB5/).
## Programming tasks
- [ ] 1(a): 98765×54321 via multu; record HI/LO.
- [ ] 1(b): -98765×-54321 via mult; record HI/LO.
- [ ] 2(a): 98765/54321 via divu; record HI/LO.
- [ ] 2(b): -98765/-54321 via div; record HI/LO.
- [ ] Task 3: Compute user-input n! using mul; determine maximum n and factorial without 32-bit overflow. State signed/unsigned criterion; manual refers to LO though mul writes a GPR.
- [ ] Task 4: Read radix 2–10 and digit string; convert to unsigned integer via repeated multiply/add.
- [ ] Task 5: Read unsigned integer and radix 2–10; convert to string via repeated division/remainders. Allocate sufficient space for radix 2.
- [ ] Task 6: Read x,y; use integer multiplication/division to display x/y as a.b with eight fractional digits. Test nonzero divisor; handling zero is recommended.
## Evidence
| Subtask | Instruction | HI | LO |
|---|---|---|---|
| 1(a) | multu | | |
| 1(b) | mult | | |
| 2(a) | divu | | |
| 2(b) | div | | |
- [ ] Maximum n: ______; factorial: ______; record overflow boundary.
## Architect's Corner
- [ ] Explain special-purpose HI/LO and datapath/control complications of arbitrary GPR pairs for 64-bit results.
## Required report
- [ ] HI/LO values for all four subparts; maximum n and factorial.
- [ ] Complete, commented source for Tasks 1–6 including subparts.
- [ ] Architect's Corner response; no separate interview specified.

## Completion log
| Date | Completed work / evidence path | Remaining issues |
|---|---|---|
| | | |

- [ ] Final review against manual before submission.
