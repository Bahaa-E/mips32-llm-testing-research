probe:
    li $v0,32
    beq $a0,$zero,p_end
    nop
    move $v0,$zero
p_scan:
    andi $t0,$a0,1
    bne $t0,$zero,p_end
    nop
    srl $a0,$a0,1
    addiu $v0,$v0,1
    b p_scan
    nop
p_end:
    jr $ra
    nop