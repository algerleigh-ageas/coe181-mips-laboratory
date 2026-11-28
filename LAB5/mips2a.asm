.text
.globl main

main:
    li   $t0, 98765        # dividend
    li   $t1, 54321        # divisor (must not be 0)

    divu $t0, $t1          # unsigned divide: LO = $t0 / $t1, HI = $t0 % $t1

    mflo $s0               # quotient  -> $s0
    mfhi $s1               # remainder -> $s1

    li   $v0, 10           # exit
    syscall