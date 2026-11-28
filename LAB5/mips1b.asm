.text
.globl main

main:
    li   $t0, -98765       # first number (negative)
    li   $t1, -54321       # second number (negative)

    mult $t0, $t1          # signed multiply: [HI, LO] = $t0 * $t1

    mfhi $s0               # copy HI into $s0
    mflo $s1               # copy LO into $s1

    li   $v0, 10           # exit
    syscall