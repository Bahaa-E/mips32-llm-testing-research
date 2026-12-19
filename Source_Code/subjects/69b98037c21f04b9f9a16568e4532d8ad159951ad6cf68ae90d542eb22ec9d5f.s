probe:
move $v0,$zero
move $t0,$zero
p_loop:
beqz $a1,p_end
nop
lw $t1,0($a0)
addiu $a0,$a0,4
addu $t0,$t0,$t1
bgez $t0,p_check
nop
move $t0,$zero
p_check:
slt $t2,$v0,$t0
beqz $t2,p_skip
nop
move $v0,$t0
p_skip:
addiu $a1,$a1,-1
b p_loop
nop
p_end:
jr $ra
nop