COE181 LAB9 Task 2 - Control signal table

36 supported instructions (34 required plus SLL and SRA); NOP is a separate reference column.
15 outputs, 21 packed bits. CSV fields are binary strings; when importing into spreadsheet software, import as text to preserve leading zeros.
The PDF divides columns into four groups for A4 landscape legibility. PNGs are 200 dpi renderings of the PDF.

Verification: controller defaults and individual instruction overrides were independently transcribed from control.v and matched to all 50 direct check() vectors in control_tb.v (37 primary columns, 13 additional direct vectors). Eight arithmetic checks complete the 58 tests previously passed on the user PC. No HDL was re-executed for this artifact.

SHA256 control.v: 6868f0906b4abdfe21744b471650b79f7f3590a7b923dc799fc34aa745b5c9b2
SHA256 control_tb.v: 861f4fd9490a9c0cdbe3a104f52c21a719ad0b7aa659c0d12eb5d3d2080e070d

The table shows raw controller outputs. Actual register-file write enable is reg_write && !reset; register zero is protected by the register file. ALU Branch_out and Jump_out are qualified by !reset in processor.v. All-zero NOP and unsupported encodings retain defaults. Some instructions have no use for selected default datapath values.
