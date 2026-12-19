probe:
    move $v0,$zero
    beq $a1,$zero,p_ret
    nop
    lw $t0,0($a0)
    li $v0,1
    li $t1,1
p_scan:
    addiu $a1,$a1,-1
    beq $a1,$zero,p_ret
    nop
    lw $t2,4($a0)
    addiu $a0,$a0,4
    slt $t3,$t0,$t2
    move $t0,$t2
    bne $t3,$zero,p_grow
    nop
    li $t1,1
    j p_scan
    nop
p_grow:
    addiu $t1,$t1,1
    slt $t4,$v0,$t1
    beq $t4,$zero,p_scan
    nop
    move $v0,$t1
    j p_scan
    nop
p_ret:
    jr $ra
    nop