probe:
    addiu $t0, $a0, -1
    move $v0, $zero
    beq $t0, $zero, p_done
    nop
p_shift:
    srl $t0, $t0, 1
    addiu $v0, $v0, 1
    bne $t0, $zero, p_shift
    nop
p_done:
    jr $ra
    nop