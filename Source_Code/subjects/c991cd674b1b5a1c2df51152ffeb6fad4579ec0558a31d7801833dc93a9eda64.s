probe:
    move $v0,$zero
    beq $a1,$zero,p_end
    nop
    li $v0,1
    li $t0,1
    lw $t1,0($a0)
p_loop:
    addiu $a1,$a1,-1
    beq $a1,$zero,p_end
    nop
    lw $t2,4($a0)
    addiu $a0,$a0,4
    slt $t3,$t1,$t2
    move $t1,$t2
    beq $t3,$zero,p_restart
    nop
    addiu $t0,$t0,1
    slt $t4,$v0,$t0
    beq $t4,$zero,p_loop
    nop
    move $v0,$t0
    b p_loop
    nop
p_restart:
    li $t0,1
    b p_loop
    nop
p_end:
    jr $ra
    nop