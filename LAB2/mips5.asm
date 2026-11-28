.data
str1:   .asciiz     "Enter a: "
str2:   .asciiz     "Enter b: "
str3:   .asciiz     "Enter c: "
str4:   .asciiz     "Result: "

.globl  main
.text
main:
	li $v0, 4
	la $a0, str1
	syscall
	
	li $v0, 5
	syscall
	move $s0, $v0 # a input
	
	li $v0, 4
	la $a0, str2
	syscall
	
	li $v0, 5
	syscall
	move $s1, $v0 # b input
	
	li $v0, 4
	la $a0, str3
	syscall
	
	li $v0, 5
	syscall
	move $s2, $v0 # c input
	
	add $s0, $s0, $s1
	addi $s2, $s2, 101
	
	sub $s0, $s0,$s2
	
	li $v0, 4
	la $a0, str4
	syscall
	
	li $v0, 1
	move $a0, $s0
	syscall
	
    
    li      $v0, 10         # service code to exit program
    syscall                 # exit program