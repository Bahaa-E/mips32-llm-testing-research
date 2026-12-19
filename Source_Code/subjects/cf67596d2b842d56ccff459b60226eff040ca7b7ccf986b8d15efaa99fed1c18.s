probe:
move $v0,$a1
addiu $a1,$a1,-1
blez $a1,p_end
nop
li $v0,1
li $t0,1
p_loop:
lw $t1,0($a0)
lw $t2,4($a0)
addiu $a0,$a0,4
beq $t1,$t2,p_extend
nop
move $t0,$zero
p_extend:
addiu $t0,$t0,1
slt $t3,$v0,$t0
beqz $t3,p_skip
nop
move $v0,$t0
p_skip:
addiu $a1,$a1,-1
bnez $a1,p_loop
nop
p_end:
jr $ra
nop