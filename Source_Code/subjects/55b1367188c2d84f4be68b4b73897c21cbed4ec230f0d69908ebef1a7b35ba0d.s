probe:
 move $v0,$a0
 slt $t0,$a0,$a1
 beq $t0,$zero,p_upper
 nop
 move $v0,$a1
p_upper:
 slt $t0,$a2,$v0
 beq $t0,$zero,p_out
 nop
 move $v0,$a2
p_out:
 jr $ra
 nop