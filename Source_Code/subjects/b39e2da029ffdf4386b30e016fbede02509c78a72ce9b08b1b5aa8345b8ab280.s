probe:
    addiu $v0, $zero, 32
    beq $a0, $zero, p_done
    nop
    move $v0, $zero
p_check:
    andi $t0, $a0, 1
    bne $t0, $zero, p_done
    nop
    addiu $v0, $v0, 1
    srl $a0, $a0, 1
    j p_check
    nop
p_done:
    jr $ra
    nop