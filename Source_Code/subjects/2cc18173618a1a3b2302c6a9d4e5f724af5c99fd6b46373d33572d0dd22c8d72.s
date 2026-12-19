probe:
li $v0,1
addiu $a1,$a1,-1
blez $a1,p_end
nop
p_loop:
lw $t0,0($a0)
lw $t1,4($a0)
addiu $a0,$a0,4
slt $t2,$t1,$t0
bnez $t2,p_fail
nop
addiu $a1,$a1,-1
bnez $a1,p_loop
nop
b p_end
nop
p_fail:
move $v0,$zero
p_end:
jr $ra
nop