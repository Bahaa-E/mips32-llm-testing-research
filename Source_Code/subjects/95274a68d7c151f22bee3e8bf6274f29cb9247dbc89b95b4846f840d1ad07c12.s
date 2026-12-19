probe:
 li $v0,1
p_loop:
 addiu $a1,$a1,-1
 blez $a1,p_end
 nop
 lw $t0,0($a0)
 lw $t1,4($a0)
 addiu $a0,$a0,4
 slt $t2,$t1,$t0
 beq $t2,$zero,p_loop
 nop
 move $v0,$zero
p_end:
 jr $ra
 nop