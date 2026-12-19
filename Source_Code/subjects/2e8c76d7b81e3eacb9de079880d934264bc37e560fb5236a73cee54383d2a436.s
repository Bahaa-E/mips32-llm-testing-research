probe:
 move $v0,$zero
 beq $a1,$zero,p_end
 nop
 lw $t0,0($a0)
 li $v0,1
 li $t2,1
p_loop:
 addiu $a1,$a1,-1
 beq $a1,$zero,p_end
 nop
 lw $t1,4($a0)
 addiu $a0,$a0,4
 beq $t1,$t0,p_same
 nop
 move $t0,$t1
 li $t2,1
 b p_loop
 nop
p_same:
 addiu $t2,$t2,1
 slt $t3,$v0,$t2
 beq $t3,$zero,p_loop
 nop
 move $v0,$t2
 b p_loop
 nop
p_end:
 jr $ra
 nop