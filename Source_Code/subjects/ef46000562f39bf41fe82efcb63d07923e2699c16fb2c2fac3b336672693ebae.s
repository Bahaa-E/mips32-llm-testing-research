probe:
    move $v0,$zero
    beq $a1,$zero,p_done
    nop
    li $v0,1
    li $t0,1
    lw $t1,0($a0)
    addiu $a1,$a1,-1
p_loop:
    beq $a1,$zero,p_done
    nop
    lw $t2,4($a0)
    addiu $a0,$a0,4
    slt $t3,$t1,$t2
    move $t1,$t2
    addiu $a1,$a1,-1
    bne $t3,$zero,p_rise
    nop
    li $t0,1
    b p_loop
    nop
p_rise:
    addiu $t0,$t0,1
    slt $t4,$v0,$t0
    beq $t4,$zero,p_loop
    nop
    move $v0,$t0
    b p_loop
    nop
p_done:
    jr $ra
    nop