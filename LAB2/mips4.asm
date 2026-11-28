.data
str1:   .asciiz     "Enter your name:  "
str2:   .asciiz     "Hello "
name:   .space      30

.globl  main
.text
main:
	li $v0, 4
	la $a0, str1
	syscall
	
	li $v0, 8
	la $a0, name
	li $a1, 30
	syscall
	
	li $v0, 4
	la $a0, str2
	syscall
	
	li $v0, 4
	la $a0, name
	syscall
    
    li      $v0, 10         # service code to exit program
    syscall                 # exit program