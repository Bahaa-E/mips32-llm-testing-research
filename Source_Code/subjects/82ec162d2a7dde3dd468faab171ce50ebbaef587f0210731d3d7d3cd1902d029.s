probe:
 move $v0,$zero
 move $t0,$zero
p_loop:
 beq $a1,$zero,p_done
 nop
 lw $t1,0($a0)
 addiu $a0,$a0,4
 beq $t0,$zero,p_inc
 nop
 beq $t1,$t2,p_inc
 nop
 move $t0,$zero
p_inc:
 addiu $t0,$t0,1
 move $t2,$t1
 slt $t3,$v0,$t0
 beq $t3,$zero,p_next
 nop
 move $v0,$t0
p_next:
 addiu $a1,$a1,-1
 j p_loop
 nop
p_done:
 jr $ra
 nop