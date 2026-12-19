probe:
 addiu $a0,$a0,-1
 move $v0,$zero
p_loop:
 beq $a0,$zero,p_end
 nop
 srl $a0,$a0,1
 addiu $v0,$v0,1
 b p_loop
 nop
p_end:
 jr $ra
 nop