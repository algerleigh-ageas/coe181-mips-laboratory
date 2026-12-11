# LABORATORY 8 — Single-Cycle MIPS Control

**COE181.1 — Computer Organization and Architecture Laboratory**

[Official standalone manual](LAB8_Standalone.html) | [Lab 8 checklist](../lab-to-do-list/lab8_to_do.md)

**Status:** Sprint 0 scaffold prepared (December 11, 2026). Control implementation, local setup, simulation, synthesis, submission and interview remain unverified.

## Workspace

The ten existing datapath source files, processor testbench, empty initialization file and Quartus project configuration are copied byte-for-byte from LAB7 at commit `7b85f6e565fe127baae0ce06aaf93b76a61a0da8`. The project file is named `lab8.qpf`; the revision and top-level entity are still `processor`, target Cyclone V 5CSEMA5F31C6. LAB7 remains unchanged.

### Required instructor resources (local only)

The public repository does not include the updated instructor memory module or benchmark data because public redistribution permissions were not verified. The original files were retrieved and inspected; place them in the following paths, or extract the prepared instructor-resources ZIP into LAB8:

- [Updated async_memory.v](https://drive.google.com/file/d/1FeKzB63fjwsFen11XBT--eH6yU6es5hM/view?usp=sharing) → `async_memory.v`
- [Lab 7 Test](https://drive.google.com/file/d/1G4G4bl_uSOISLC_SdxSUoaa9Akb0QqKh/view?usp=sharing) → `benchmarks/lab7-test/`
- [No-Branch Hello World](https://drive.google.com/file/d/1G4GvW6bwpPhFop-S3CGntJyCV5GymdK3/view?usp=sharing) → `benchmarks/nbhelloworld/`

Each benchmark has seven original files; its four RAM initialization files are intentionally empty. The updated memory source initializes all four byte banks to 8'hAD before loading the initialization files. These paths are excluded from Git staging by the local .gitignore. The Quartus project requires the local updated memory module before compilation.

### Next: Task 1

Create a combinational `control.v` with a 32-bit instruction input and seven control outputs: reg_dst, reg_write, alu_src, alu_func (6 bits), mem_read, mem_write and mem_to_reg. Connect it to processor.v and add it to the Quartus project. No control module or decoding logic is provided at this stage.

Before benchmark execution, override the PC reset parameter to 32'h003FFFFC in LAB8, configure the ROM and four RAM initialization paths, and adjust the testbench duration. The copied 500 ns testbench and original PC reset are intentionally unchanged. Review timing constraints and warnings during full compilation; ModelSim or instructor-approved alternative evidence is still required.

No new simulation or synthesis results are claimed.
