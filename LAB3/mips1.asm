.data

input_prompt1: .asciiz "Enter the A integer: "
input_prompt2: .asciiz "\nEnter the B integer: "

result: .asciiz "\nThe result is: "
.text
.globl main

main:

	li $v0, 4
	la $a0, input_prompt1
	syscall

	li $v0, 5
	syscall
	move $s0, $v0

	li $v0, 4
	la $a0, input_prompt2
	syscall
	
	li $v0, 5
	syscall
	move $s1, $v0
	
	sll $t0, $s1, 1
	addu $t1, $s0, $t0
	addiu $s2, $t1, -5
	
	li $v0, 4
	la $a0, result
	syscall
	
	li $v0, 1
	move $a0, $s2
	syscall

	li $v0, 10
	syscall