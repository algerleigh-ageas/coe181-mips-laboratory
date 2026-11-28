.data

str1: .asciiz "Enter a number: "
str2: .asciiz "The hex version of the number is: 0x"

.text
.globl main

main:
	
	li $v0, 4
	la $a0, str1 # display prompt
	syscall
	
	li $v0, 5
	syscall
	move $s0, $v0 # read number
	
	li $s1, 8 # counter for the number of hex digits (32 bits / 4)
	move $t0, $s0 # copy number to temporary registers
	
	li $v0, 4
	la $a0, str2 # display "0x"
	syscall
	
	# logic is to take the top 4 bits, convert to a character, print, then shift left
	
	print_loop:
		
		srl $t1, $t0, 28 # t1 is the top 4 bits and will be displayed
		
		move $t2, $t1
		addiu $t2, $t2, -10 # t2 is negative if the digit is less than 10
		
		addiu $t1, $t1, 48 # add 48 because it is ascii, now it is 0 to 9
		bltz $t2, skip # skip if it is a number 0 to 9
		
		addiu $t1, $t1, 7 # if 10 or greater, add 7 more (48 + 7 = 55) to get A to F
		
		skip:
		
		# print the digit
		
		li $v0, 11
		move $a0, $t1
		syscall
		
		sll $t0, $t0, 4 # shift left to get the next digit on top
		
		addiu $s1, $s1, -1 # one less digit to print
		bnez $s1, print_loop # loop until the counter is 0
	
	li $v0, 10
	syscall