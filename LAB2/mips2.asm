# Title: Task 2 - double the number
# Author: Alger Leigh L. Ageas
# Date: 8/29/2026
# Description:
# Input:
# Output:
################### Data segment #####################
.data

 input1: .asciiz "Enter a  number: "
 output: .asciiz "The doubled number is: "
 
################### Code segment #####################

.text
.globl main

main:				# main function entry

	li $v0, 4 # print enter a number
	la $a0, input1
	syscall
	
	li $v0, 5 # input number
	syscall
	move $s0, $v0
	
	move $s1, $s0
	add $s2, $s0, $s1
	
	li $v0, 4
	la $a0, output
	syscall
	
	li $v0, 1
	move $a0, $s2
	syscall
	
li $v0, 10 
syscall				# system call to exit program