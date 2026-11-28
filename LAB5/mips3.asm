.data
str1: .asciiz "Enter n: "
str2: .asciiz "Result: "

.text
.globl main

main:
	li $v0, 4
	la $a0, str1
	syscall
	
	li $v0, 5
	syscall
	move $t0, $v0
	
	li $s0, 1
	
	loop:
	
		blez $t0, end
		mul $s0, $s0, $t0
		addiu $t0, $t0, -1
		j loop
		
	end:
	
		li $v0, 4
		la $a0, str2
		syscall
		
		li $v0, 1
		move $a0, $s0
		syscall
		
		li $v0, 10
		syscall