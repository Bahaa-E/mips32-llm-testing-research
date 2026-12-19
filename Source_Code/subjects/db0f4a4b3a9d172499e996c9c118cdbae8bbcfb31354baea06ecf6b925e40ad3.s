probe:
    move $v0,$zero
    beq $a1,$zero,p_done
    nop
    lw $t0,0($a0)
    li $t2,1
    li $v0,1
p_next:
    addiu $a1,$a1,-1
    beq $a1,$zero,p_done
    nop
    lw $t1,4($a0)
    addiu $a0,$a0,4
    beq $t0,$t1,p_extend
    nop
    move $t0,$t1
    li $t2,1
    j p_next
    nop
p_extend:
    addiu $t2,$t2,1
    slt $t3,$v0,$t2
    beq $t3,$zero,p_next
    nop
    move $v0,$t2
    j p_next
    nop
p_done:
    jr $ra
    nop