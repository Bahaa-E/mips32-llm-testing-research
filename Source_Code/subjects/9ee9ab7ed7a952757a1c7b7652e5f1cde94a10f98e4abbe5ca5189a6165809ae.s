probe:
    slt $t0, $a0, $a1
    subu $v0, $a0, $a1
    beq $t0, $zero, p_done
    nop
    subu $v0, $zero, $v0
p_done:
    jr $ra
    nop