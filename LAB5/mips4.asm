.data
str1: .asciiz "Enter radix (2-10): "
str2: .asciiz "Enter digit string: "
str3: .asciiz "Unsigned integer value: "
space: .space 40

.text
.globl main

main:
    li   $v0, 4
    la   $a0, str1
    syscall

    li   $v0, 5
    syscall
    move $s1, $v0

    li   $v0, 4
    la   $a0, str2
    syscall

    li   $v0, 8
    la   $a0, space
    li   $a1, 40
    syscall

    la   $t0, space
    li   $s0, 0
    li   $t2, 10

loop:
    lb   $t1, ($t0)
    beqz $t1, end
    beq  $t1, $t2, end
    addiu $t1, $t1, -48
    mul  $s0, $s0, $s1
    addu $s0, $s0, $t1
    addiu $t0, $t0, 1
    j    loop

end:
    li   $v0, 4
    la   $a0, str3
    syscall

    li   $v0, 36
    move $a0, $s0
    syscall

    li   $v0, 10
    syscall