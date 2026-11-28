.data
str1: .asciiz "Enter x: "
str2: .asciiz "Enter y: "
str3: .asciiz "Result: "
dot: .asciiz "."
undefined: .asciiz "Cannot divide by zero"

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

    beqz $s1, error

    div  $s0, $s1
    mflo $t0
    mfhi $t1

    li   $v0, 4
    la   $a0, str3
    syscall

    li   $v0, 1
    move $a0, $t0
    syscall

    li   $v0, 4
    la   $a0, dot
    syscall

    li   $t2, 8
    li   $t3, 10

start_divide:
    mul  $t1, $t1, $t3
    div  $t1, $s1
    mflo $a0
    mfhi $t1
    li   $v0, 1
    syscall
    addiu $t2, $t2, -1
    bnez $t2, start_divide

    li   $v0, 10
    syscall

error:
    li   $v0, 4
    la   $a0, undefined
    syscall

    li   $v0, 10
    syscall