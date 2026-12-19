probe:
 move $v0,$a0
 bgez $v0,p_y
 nop
 subu $v0,$zero,$v0
p_y:
 bgez $a1,p_loop
 nop
 subu $a1,$zero,$a1
p_loop:
 beq $a1,$zero,p_end
 nop
 divu $v0,$a1
 move $v0,$a1
 mfhi $a1
 b p_loop
 nop
p_end:
 jr $ra
 nop