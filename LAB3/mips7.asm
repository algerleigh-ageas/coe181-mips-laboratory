.data

enter_int: .asciiz "\nEnter an integer number: "
result: .asciiz "\n Flipped Result: "

.text

.globl main

main:	

	
	li $v0, 4
	la $a0, enter_int
	syscall
	
	li $v0, 5
	syscall
	move $s0, $v0
	
	li $s6, 0
	li $s5, 32 #bit counter
	#loop
	
	loop:	

		#important registers
		
		# s0 - original number
		# s1 - grabbed odd number
		# s2 - grabbed even number
		# t0 - mask of all 0s except position of odd
		# t1 - mask of all 1s except position of odd
		
		# t4 - mask of all 0s except position of even
		# t5 - mask of all 1s except position of even
		
		li $s7, 1
		
		sllv $t0, $s7, $s6
		not $t1, $t0
		
		and $s1, $s0, $t0 # grabbed odd number from bit position s6
		
		addi $t7, $s6, 1 # pos + 1 or left of odd position
		sllv $t4, $s7, $t7 # grabbed number from bit position s6 + 1
		not $t5, $t4
		and $s2, $s0, $t4 # grabbed even number from bit position s6 + 1
		
		#flip numbers:
		sll $s1, $s1, 1 # new even
		srl $s2, $s2, 1 # new odd
		
		and $t6 ,$s0, $t1
		or $s0, $t6, $s2
		
		and $t6 ,$s0, $t5
		or $s0, $t6, $s1
		
		addi $s6, $s6, 2 # increments 2 every end of the loop
		
		beq $s6, $s5, print_result
		
		j loop
	#print result
	
	print_result:
	li $v0, 4
	la $a0, result
	syscall
	
	li $v0, 1
	move $a0, $s0
	syscall
	
	li $v0, 10
	syscall
