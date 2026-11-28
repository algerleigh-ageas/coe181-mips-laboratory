.data

str1: .asciiz "Enter n1: "
str2: .asciiz "Enter n2: "

sum: .asciiz "\nThe sum of all numbers between n1 and n2 is: "
.text

.globl main

main:

	li $v0, 4
	la $a0, str1
	syscall
	
	li $v0, 5
	syscall
	move $s0, $v0
	
	li $v0, 4
	la $a0, str2
	syscall
	
	li $v0, 5
	syscall
	move $s1, $v0
	
	move $t0, $s0
	move $t1, $s1
	
	li $s3, 0 # stores the sum
	loop:
  		bgt $t0, $t1, done
   		addu $s3, $s3, $t0
  		addiu $t0, $t0, 1
   		j loop
	done:
	
	li $v0, 4
	la $a0, sum
	syscall
	
	li $v0, 1
	move $a0, $s3
	syscall
	
	li $v0, 10
	syscall