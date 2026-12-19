probe:
    move $v0,$zero
    beq $a1,$zero,p_done
    nop
    li $t0,1
    li $v0,1
    lw $t1,0($a0)
p_step:
    addiu $a1,$a1,-1
    beq $a1,$zero,p_done
    nop
    lw $t2,4($a0)
    addiu $a0,$a0,4
    slt $t3,$t1,$t2
    move $t1,$t2
    bne $t3,$zero,p_extend
    nop
    li $t0,1
    b p_step
    nop
p_extend:
    addiu $t0,$t0,1
    slt $t4,$v0,$t0
    beq $t4,$zero,p_step
    nop
    move $v0,$t0
    b p_step
    nop
p_done:
    jr $ra
    nop