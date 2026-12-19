probe:
move $v0,$zero
addiu $a1,$a1,-1
blez $a1,p_done
nop
lw $t0,0($a0)
p_loop:
lw $t1,4($a0)
addiu $a0,$a0,4
subu $t2,$t0,$t1
slt $t3,$v0,$t2
beqz $t3,p_peak
nop
move $v0,$t2
p_peak:
slt $t3,$t0,$t1
beqz $t3,p_next
nop
move $t0,$t1
p_next:
addiu $a1,$a1,-1
bnez $a1,p_loop
nop
p_done:
jr $ra
nop