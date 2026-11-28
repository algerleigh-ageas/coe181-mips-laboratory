.data

enter_alpha: .asciiz "\nEnter an alphabetic character: "
result: .asciiz "\n Result: "
.text

.globl main

main:	
	li $v0, 4
	la $a0, enter_alpha #assume that the user always inputs an alphabetic character
	syscall
	
	li $v0, 12
	syscall
	
	move $s0, $v0
	
	#check if this is a caps using ascii number by subtracting -91.
	#if negative then is lowercase, else uppercase
	
	addiu $t0, $s0, -91
	
	blez $t0, is_lower
	is_upper:
	addiu $s1, $s0, -32
	
	j print_result
	
	is_lower:
	addiu $s1, $s0, 32
	
	print_result:
	li $v0, 4
	la $a0, result
	syscall
	
	move $a0, $s1
	
	li $v0, 11
	syscall
	
	li $v0, 10
	syscall
