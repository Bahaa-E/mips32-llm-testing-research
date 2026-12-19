probe:
 li $v0,1
 slti $t0,$a1,2
 bne $t0,$zero,p_end
 nop
 lw $t0,0($a0)
p_loop:
 lw $t1,4($a0)
 addiu $a0,$a0,4
 slt $t2,$t1,$t0
 bne $t2,$zero,p_bad
 nop
 move $t0,$t1
 addiu $a1,$a1,-1
 slti $t2,$a1,2
 beq $t2,$zero,p_loop
 nop
 b p_end
 nop
p_bad:
 move $v0,$zero
p_end:
 jr $ra
 nop