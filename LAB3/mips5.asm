.data

enter_int: .asciiz "\nEnter an integer number: "
bit_pos: .asciiz "\nEnter a bit position: "
result: .asciiz "\n Result: "
.text

.globl main

main:	
	li $v0, 4
	la $a0, enter_int
	syscall
	
	li $v0, 5
	syscall
	move $s0, $v0
	
	li $v0, 4
	la $a0, bit_pos
	syscall
	
	li $v0, 5
	syscall
	move $s1, $v0
	
	srav $s2, $s0, $s1
	
	andi $s3, $s2, 1
	
	li $v0, 4
	la $a0, result
	syscall
	
	
	
	li $v0, 1
	move $a0, $s3
	syscall
	
	#s0 = integer
	#s1 = bit position
	
	
	li $v0, 10
	syscall
