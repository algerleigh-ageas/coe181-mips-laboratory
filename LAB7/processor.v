// Question 2: exact top-level module and port names from the Lab 7 manual.
module processor(
    input clock,
    input reset,
    input [7:0] serial_in,
    input serial_valid_in,
    input serial_ready_in,
    output [7:0] serial_out,
    output serial_rden_out,
    output serial_wren_out
);
    // TODO Q2: declare datapath wires and instantiate modules.
    // Instruction ROM addr_in must connect to PC_next, not PC.
    // Data memory size_in must be 2'b11 for Lab 7.
    // Connect serial ports directly to the data memory.
    // Set all required INIT_PROGRAM parameters to blank.memh.
    // Control implementation is deferred to Lab 8.
endmodule
