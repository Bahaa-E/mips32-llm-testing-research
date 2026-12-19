probe:
    addiu $t0, $a0, -1
    addu $v0, $zero, $zero
p_bits:
    beq $t0, $zero, p_done
    nop
    srl $t0, $t0, 1
    addiu $v0, $v0, 1
    beq $zero, $zero, p_bits
    nop
p_done:
    jr $ra
    nop