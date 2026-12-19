probe:
    addu $v0, $a1, $zero
    slt $t0, $a0, $a1
    bne $t0, $zero, p_done
    nop
    addu $v0, $a2, $zero
    slt $t0, $a2, $a0
    bne $t0, $zero, p_done
    nop
    addu $v0, $a0, $zero
p_done:
    jr $ra
    nop