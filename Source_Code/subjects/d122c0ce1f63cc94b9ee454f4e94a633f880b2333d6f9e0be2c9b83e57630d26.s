probe:
li $v0,32
beqz $a0,p_end
nop
move $v0,$zero
p_loop:
andi $t0,$a0,1
bnez $t0,p_end
nop
srl $a0,$a0,1
addiu $v0,$v0,1
b p_loop
nop
p_end:
jr $ra
nop