probe:
sra $t0,$a0,31
xor $a0,$a0,$t0
subu $a0,$a0,$t0
li $t1,10
move $v0,$zero
move $t2,$zero
p_loop:
divu $a0,$t1
mfhi $t3
mflo $a0
xor $t3,$t3,$t2
subu $t3,$t3,$t2
addu $v0,$v0,$t3
nor $t2,$t2,$zero
bne $a0,$zero,p_loop
nop
jr $ra
nop