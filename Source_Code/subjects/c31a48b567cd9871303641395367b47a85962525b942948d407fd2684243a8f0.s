probe:
move $v0,$zero
addiu $a1,$a1,-1
blez $a1,p_done
nop
p_loop:
lw $t0,0($a0)
lw $t1,4($a0)
addiu $a0,$a0,4
beqz $t0,p_skip
nop
beqz $t1,p_skip
nop
xor $t2,$t0,$t1
srl $t2,$t2,31
addu $v0,$v0,$t2
p_skip:
addiu $a1,$a1,-1
bnez $a1,p_loop
nop
p_done:
jr $ra
nop