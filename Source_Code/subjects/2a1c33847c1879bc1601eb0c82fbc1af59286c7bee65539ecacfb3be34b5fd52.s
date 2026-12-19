probe:
addiu $sp,$sp,-32
sw $ra,28($sp)
sw $a0,24($sp)
sw $a1,20($sp)
sw $zero,16($sp)
p_loop:
lw $t0,20($sp)
lw $t1,24($sp)
beq $t0,$zero,p_end
nop
lw $a0,0($t1)
addiu $t0,$t0,-1
addiu $t1,$t1,4
sw $t0,20($sp)
sw $t1,24($sp)
jal magnitude
nop
lw $t2,16($sp)
nop
addu $t2,$t2,$v0
sw $t2,16($sp)
b p_loop
nop
p_end:
lw $ra,28($sp)
lw $v0,16($sp)
addiu $sp,$sp,32
jr $ra
nop