probe:
 move $v0,$a0
 slt $t0,$a0,$a1
 beq $t0,$zero,p_high
 nop
 move $v0,$a1
p_high:
 slt $t0,$a2,$v0
 beq $t0,$zero,p_end
 nop
 move $v0,$a2
p_end:
 jr $ra
 nop