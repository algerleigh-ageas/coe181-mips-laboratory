.text
.globl main

main:
    li   $t0, -98765       # dividend (negative)
    li   $t1, -54321       # divisor (negative)

    div  $t0, $t1          # signed divide: LO = $t0 / $t1, HI = $t0 % $t1

    mflo $s0               # quotient  -> $s0
    mfhi $s1               # remainder -> $s1

    li   $v0, 10           # exit
    syscall