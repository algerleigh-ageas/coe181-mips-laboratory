.data
str1:   .asciiz     "Enter a: "
str2:   .asciiz     "Enter b: "
equalstr:   .asciiz     "equal"
notequalstr:   .asciiz  "not equal"

.globl  main
.text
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
	
	li $v0, 4
	beq $s1, $s0, equal
	j not_equal
	
	equal: 
		la $a0, equalstr
		j terminate
	not_equal:
		la $a0, notequalstr
    
    terminate: 
    syscall
    li      $v0, 10         # service code to exit program
    syscall                 # exit program