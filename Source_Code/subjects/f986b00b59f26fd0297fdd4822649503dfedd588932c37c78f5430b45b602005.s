probe:
move $v0,$zero
p_loop:
beq $a2,$zero,p_end
nop
lw $t0,0($a0)
lw $t1,0($a1)
addiu $a2,$a2,-1
slt $t2,$t0,$t1
slt $v0,$t1,$t0
subu $v0,$v0,$t2
addiu $a0,$a0,4
addiu $a1,$a1,4
beq $v0,$zero,p_loop
nop
p_end:
jr $ra
nop