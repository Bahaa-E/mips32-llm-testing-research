probe:
 addiu $t0,$a0,-1
 move $v0,$zero
p_shift:
 beq $t0,$zero,p_done
 nop
 srl $t0,$t0,1
 addiu $v0,$v0,1
 b p_shift
 nop
p_done:
 jr $ra
 nop