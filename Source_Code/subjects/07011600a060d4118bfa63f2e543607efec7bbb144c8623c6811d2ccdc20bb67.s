probe:
 li $v0,1
p_loop:
 slti $t0,$a1,2
 bne $t0,$zero,p_done
 nop
 lw $t1,0($a0)
 lw $t2,4($a0)
 addiu $a0,$a0,4
 slt $t3,$t2,$t1
 addiu $a1,$a1,-1
 beq $t3,$zero,p_loop
 nop
 move $v0,$zero
p_done:
 jr $ra
 nop