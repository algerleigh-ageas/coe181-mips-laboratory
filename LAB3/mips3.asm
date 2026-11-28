.data

new_line: .asciiz "\n"

.text

.globl main

main:

	li $s1, 0x87654321

	sll 	$s2,$s1, 16		# $s2 = 0x43210000
	srl 	$s3,$s1, 8		# $s3 = 0x00876543
	sra 	$s4,$s1, 12		# $s4 = 0xfff87654
	
	li $v0, 34
	move $a0, $s2
	syscall
	
	li $v0, 4
	la $a0, new_line
	syscall
	
	li $v0, 34
	move $a0, $s3
	syscall
	
	li $v0, 4
	la $a0, new_line
	syscall
	
	li $v0, 34
	move $a0, $s4
	syscall
	
	li $v0, 10
	syscall