probe:
move $v0,$a1
addiu $a1,$a1,-1
blez $a1,p_done
nop
li $t0,1
li $v0,1
p_loop:
lw $t1,0($a0)
lw $t2,4($a0)
addiu $a0,$a0,4
slt $t3,$t1,$t2
bnez $t3,p_extend
nop
move $t0,$zero
p_extend:
addiu $t0,$t0,1
slt $t4,$v0,$t0
beqz $t4,p_next
nop
move $v0,$t0
p_next:
addiu $a1,$a1,-1
bnez $a1,p_loop
nop
p_done:
jr $ra
nop