probe:
 move $v0,$zero
p_loop:
 slti $t0,$a1,2
 bne $t0,$zero,p_done
 nop
 lw $t1,0($a0)
 lw $t2,4($a0)
 addiu $a0,$a0,4
 slt $t3,$t1,$t2
 addu $v0,$v0,$t3
 addiu $a1,$a1,-1
 b p_loop
 nop
p_done:
 jr $ra
 nop