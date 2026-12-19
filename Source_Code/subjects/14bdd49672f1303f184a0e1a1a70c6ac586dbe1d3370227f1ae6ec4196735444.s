probe:
    addiu $t0, $a0, -1
    addu $v0, $zero, $zero
    beq $t0, $zero, p_end
    nop
p_bits:
    srl $t0, $t0, 1
    addiu $v0, $v0, 1
    bne $t0, $zero, p_bits
    nop
p_end:
    jr $ra
    nop