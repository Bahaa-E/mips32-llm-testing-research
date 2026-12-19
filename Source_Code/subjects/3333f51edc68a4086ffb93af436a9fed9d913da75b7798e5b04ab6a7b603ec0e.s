probe:
 bgez $a0,p_init
 nop
 subu $a0,$zero,$a0
p_init:
 li $t0,10
 move $v0,$zero
p_loop:
 divu $a0,$t0
 mflo $a0
 addiu $v0,$v0,1
 bne $a0,$zero,p_loop
 nop
 jr $ra
 nop