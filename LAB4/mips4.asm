.data
str1: .asciiz "Enter nth position: "
str2: .asciiz "Result: "

.text
.globl main

main:
	li $v0, 4
	la $a0, str1 # display prompt
	syscall
	
	li $v0, 5
	syscall
	move $s0, $v0 # read n
	
	li $t1, 0 # fib0 (previous number)
	li $t2, 1 # fib1 (current number)
	li $t3, 2 # i, the loop counter
	
	loop:
		bgt $t3, $s0, end_loop # stop when i > n
		
		move $t4, $t1 # temp = fib0
		move $t1, $t2 # fib0 = fib1
		addu $t2, $t4, $t2 # fib1 = temp + fib1
		
		addiu $t3, $t3, 1 # i++
		j loop
	
	end_loop:
	
	
	bgtz $s0, print_result
	li $t2, 0 # n is 0 or negative, so the answer is 0
	
	print_result:
	
	li $v0, 4
	la $a0, str2
	syscall
	
	li $v0, 1
	move $a0, $t2
	syscall
	
	li $v0, 10
	syscall