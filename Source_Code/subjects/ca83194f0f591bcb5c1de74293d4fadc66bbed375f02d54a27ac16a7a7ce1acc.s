probe:
    slt $t0, $a0, $a1
    bne $t0, $zero, p_reverse
    nop
    subu $v0, $a0, $a1
    jr $ra
    nop
p_reverse:
    subu $v0, $a1, $a0
    jr $ra
    nop