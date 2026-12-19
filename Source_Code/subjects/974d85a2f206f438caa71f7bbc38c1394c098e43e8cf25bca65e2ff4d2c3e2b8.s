probe:
 slt $t0,$a0,$a1
 subu $v0,$a0,$a1
 beq $t0,$zero,p_end
 nop
 subu $v0,$a1,$a0
p_end:
 jr $ra
 nop