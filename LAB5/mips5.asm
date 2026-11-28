.data
str1: .asciiz "Enter an unsigned integer: "
str2: .asciiz "Enter radix (2-10): "
str3: .asciiz "Result: "
space: .space 34

.text
.globl main

main:
    li   $v0, 4
    la   $a0, str1
    syscall

    li   $v0, 5
    syscall
    move $s0, $v0

    li   $v0, 4
    la   $a0, str2
    syscall

    li   $v0, 5
    syscall
    move $s1, $v0

    la   $t0, space
    addiu $t0, $t0, 33
    sb   $zero, ($t0)

loop:
    divu $s0, $s1
    mflo $s0
    mfhi $t1
    addiu $t1, $t1, 48
    addiu $t0, $t0, -1
    sb   $t1, ($t0)
    bnez $s0, loop

    li   $v0, 4
    la   $a0, str3
    syscall

    li   $v0, 4
    move $a0, $t0
    syscall

    li   $v0, 10
    syscall