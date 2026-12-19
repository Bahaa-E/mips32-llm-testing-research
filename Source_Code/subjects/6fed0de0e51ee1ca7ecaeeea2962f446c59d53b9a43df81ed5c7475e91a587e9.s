probe:
    slt $t0, $a0, $a1
    bne $t0, $zero, p_low
    nop
    slt $t0, $a2, $a0
    bne $t0, $zero, p_high
    nop
    addu $v0, $a0, $zero
    jr $ra
    nop
p_low:
    addu $v0, $a1, $zero
    jr $ra
    nop
p_high:
    addu $v0, $a2, $zero
    jr $ra
    nop