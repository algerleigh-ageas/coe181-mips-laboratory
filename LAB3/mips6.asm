.data

enter_int: .asciiz "\nEnter a signed integer number: "
orig_print: .asciiz "\n The original number is: "
result: .asciiz "\n Result: "
point_five: .asciiz ".5"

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
	la $a0, orig_print
	syscall
	
	li $v0, 1
	move $a0, $s0
	syscall
	
	sll  $t0, $s0, 5
	sll  $t1, $s0, 4
	addu $t2, $t0, $t1
	addu $t2, $t2, $s0
	
	sra  $s1, $t2, 1
	
	
	li $v0, 4
	la $a0, result
	syscall
	
	li $v0, 1
	move $a0, $s1
	syscall
	#============================#
	#check for the 0.5
	
	andi $t3, $s0, 1 # masks the last bit of the number to check if it is an odd number
	beqz $t3, exit_program
	
	#============================#
	
	li   $v0, 4
   	la   $a0, point_five
    	syscall
	
	#s0 = integer
	#s1 = bit position
	
	exit_program:
	li $v0, 10
	syscall
