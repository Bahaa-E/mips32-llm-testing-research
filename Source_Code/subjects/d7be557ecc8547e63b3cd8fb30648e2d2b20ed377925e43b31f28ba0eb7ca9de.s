probe:
    move $v0,$zero
    beq $a1,$zero,p_end
    nop
    li $v0,1
    li $t0,1
p_loop:
    addiu $a1,$a1,-1
    beq $a1,$zero,p_end
    nop
    lw $t1,0($a0)
    lw $t2,4($a0)
    addiu $a0,$a0,4
    slt $t3,$t1,$t2
    bne $t3,$zero,p_rise
    nop
    li $t0,1
    j p_loop
    nop
p_rise:
    addiu $t0,$t0,1
    slt $t3,$v0,$t0
    beq $t3,$zero,p_loop
    nop
    move $v0,$t0
    j p_loop
    nop
p_end:
    jr $ra
    nop