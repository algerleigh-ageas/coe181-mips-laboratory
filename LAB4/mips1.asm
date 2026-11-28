.data

str1: .asciiz "Enter an integer: "
str2: .asciiz "There are this many number of 1's in the integer: "
.text
.globl main

main:
	li $v0, 4
	la $a0, str1 # display prompt
	syscall
	
	li $v0, 5
	syscall
	move $s0, $v0 # read number
	
	# logic
	
	# end to print
	
	li $s1, 32 # counter of number of bits
	li $s3, 0 # number of 1's
	
	# logic is to loop and shift right until the counter is 0
	
	move $t0, $s0 # copy number to temporary registers
	loop:

		andi $t1, $t0, 1 # masks the LSB of the number
		
		beqz $t1, skip # skip count if it is 0
		
		addiu $s3, $s3, 1
		skip:
		srl $t0, $t0, 1  # shift right to get the next bit
		
		addiu $s1, $s1, -1
		bnez $s1, loop
	
	li $v0, 4
	la $a0, str2
	syscall
	
	li $v0, 1
	move $a0, $s3
	syscall
	
	li $v0, 10
	syscall
