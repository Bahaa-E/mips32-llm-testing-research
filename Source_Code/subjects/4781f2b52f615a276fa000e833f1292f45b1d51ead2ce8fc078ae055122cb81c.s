probe:
 move $v0,$zero
 beq $a1,$zero,p_end
 nop
 lw $t0,0($a0)
p_loop:
 addiu $a1,$a1,-1
 beq $a1,$zero,p_end
 nop
 lw $t1,4($a0)
 addiu $a0,$a0,4
 subu $t2,$t0,$t1
 bltz $t2,p_peak
 nop
 slt $t3,$v0,$t2
 beq $t3,$zero,p_loop
 nop
 move $v0,$t2
 j p_loop
 nop
p_peak:
 move $t0,$t1
 j p_loop
 nop
p_end:
 jr $ra
 nop