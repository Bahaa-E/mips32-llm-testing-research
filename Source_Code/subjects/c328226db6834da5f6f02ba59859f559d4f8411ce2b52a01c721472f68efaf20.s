probe:
    addiu $v0, $zero, 32
    beq $a0, $zero, p_end
    nop
    move $v0, $zero
p_check:
    andi $t0, $a0, 1
    bne $t0, $zero, p_end
    nop
    srl $a0, $a0, 1
    addiu $v0, $v0, 1
    j p_check
    nop
p_end:
    jr $ra
    nop