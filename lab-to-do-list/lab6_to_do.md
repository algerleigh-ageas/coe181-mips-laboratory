# LAB 6 — Tracing the Datapath: To-do List

**Source:** [Official Lab 6 manual](../LAB6/COE181.1%20Computer%20Organization%20and%20Architecture%20Laboratory%20-%20Lab%206.pdf). Checklist updated to reflect completed guided traces and the uploaded report. No coding or separate interview is required.

**Lab completion status:** DONE (report completed and uploaded to repository)

**Progress:** Complete | **Last worked on:** 2026-11-29 | **Blockers:** None for report completion; instructor submission/grading not verified.

**Completion evidence:** [Completed LAB 6 report](../LAB6/AGEAS-COE181-LAB6.docx), uploaded in commit `c959c56d`. Both traces and Architect's Corner were completed through a guided laboratory session; the report was technically and visually reviewed before upload.

**Completion rule:** Change the lab completion status to DONE only after all instructor-required tasks and deliverables are completed and verified, including the interview where required. Optional recommendations do not block completion. An unverified lab remains NOT DONE in this tracker even if work exists elsewhere.

## Preparation — no coding required
- [x] Study Figures 6.1/6.2: fetch/decode/execute, PC, instruction memory, register file, ALU, data memory and muxes.
- [x] Review RegWrite, ALUSrc, MemtoReg, MemRead, MemWrite, ALUOp.
- [x] Use initial state $s1=100 (0x00000064), $s2=-10 (0xFFFFFFF6), memory[104]=9999 (0x0000270F).
## Task 1 — addu $t1,$s1,$s2
- [x] Review manual encoding 0x02324821 and opcode,rs,rt,rd,shamt,funct fields.
- [x] (1) Register file: both read register numbers and 32-bit read values.
- [x] (2) ALU input: ALUSrc and both operands.
- [x] (3) ALU operation and 32-bit result.
- [x] (4) MemRead/MemWrite and whether memory acts.
- [x] (5) MemtoReg, RegWrite, destination register, written value and final $t1.
## Task 2 — lw $t2,4($s1)
- [x] Review opcode,rs,rt,immediate. **Manual discrepancy:** printed code 0x8E320004 does not match stated rt=01010 ($t2). The report documents the discrepancy and uses the intended assembly instruction, encoded as 0x8E2A0004. The printed word instead targets $s2; instructor confirmation has not been obtained.
- [x] (1) Register file/sign extension: read number/value, 16-bit immediate and 32-bit extension.
- [x] (2) ALUSrc and both operands.
- [x] (3) ALU operation and calculated 32-bit address.
- [x] (4) MemRead/MemWrite and 32-bit value read from memory.
- [x] (5) MemtoReg, RegWrite, destination number, written value and final $t2.
## Architect's Corner
- [x] Explain ALU reuse for arithmetic/address calculation and drawbacks of separate address calculator.
## Required report
- [x] Single neatly formatted document with both five-step traces, explicit bus values/control signals, and Architect's Corner paragraph.
- [x] No coding or separate interview specified.

## Completion log
| Date | Completed work / evidence path | Remaining issues |
|---|---|---|
| 2026-11-29 | Both five-step traces, Architect's Corner and completed report: [AGEAS-COE181-LAB6.docx](../LAB6/AGEAS-COE181-LAB6.docx) | Instructor submission/grading and confirmation of manual typo not verified. |

- [x] Final report review against manual (submission to instructor not verified).
