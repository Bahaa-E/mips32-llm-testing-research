probe:
sltu $v0,$zero,$a1
li $t2,1
p_loop:
addiu $a1,$a1,-1
blez $a1,p_end
nop
lw $t0,0($a0)
lw $t1,4($a0)
addiu $a0,$a0,4
slt $t3,$t0,$t1
bne $t3,$zero,p_inc
nop
move $t2,$zero
p_inc:
addiu $t2,$t2,1
slt $t3,$v0,$t2
beq $t3,$zero,p_loop
nop
move $v0,$t2
b p_loop
nop
p_end:
jr $ra
nop