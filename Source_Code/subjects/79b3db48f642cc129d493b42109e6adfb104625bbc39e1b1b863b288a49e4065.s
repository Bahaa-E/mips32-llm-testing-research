probe:
bgez $a0,p_begin
nop
subu $a0,$zero,$a0
p_begin:
move $v0,$zero
li $t0,10
p_pair:
divu $a0,$t0
mfhi $t1
mflo $a0
addu $v0,$v0,$t1
nop
divu $a0,$t0
mfhi $t1
mflo $a0
subu $v0,$v0,$t1
bnez $a0,p_pair
nop
jr $ra
nop