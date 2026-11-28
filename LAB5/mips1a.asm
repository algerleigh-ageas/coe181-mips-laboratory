.text
.globl main

main:
    li   $t0, 98765        # first number
    li   $t1, 54321        # second number

    multu $t0, $t1         # unsigned multiply: [HI, LO] = $t0 * $t1

    mfhi $s0               # copy HI (upper 32 bits) into $s0
    mflo $s1               # copy LO (lower 32 bits) into $s1

    li   $v0, 10           # exit
    syscall
