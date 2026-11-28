# Title: Task 1 - Addition
# Author: Alger Leigh L. Ageas
# Date: 8/29/2026
# Description:
# Input:
# Output:
################### Data segment #####################

.data

 input1: .asciiz "Enter the   number: "
 input2: .asciiz "Enter the second number: "
 
 output: .asciiz "The sum is: "
 
################### Code segment #####################

.text
.globl main

main:				# main function entry

	li $v0, 4
	la $a0, input1
	syscall
	
	li $v0, 5
	syscall
	move $s0, $v0
	
	li $v0, 4
	la $a0, input2
	syscall
	
	li $v0, 5
	syscall
	move $s1, $v0
	
	add $s2, $s0, $s1
	
	li $v0, 4
	la $a0, output
	syscall
	
	li $v0, 1
	move $a0, $s2
	syscall
	
li $v0, 10 
syscall				# system call to exit program