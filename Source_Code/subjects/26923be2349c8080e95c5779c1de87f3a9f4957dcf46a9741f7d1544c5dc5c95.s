probe:
    slt $t0, $a0, $a1
    move $v0, $a1
    bne $t0, $zero, p_done
    nop
    slt $t0, $a2, $a0
    move $v0, $a2
    bne $t0, $zero, p_done
    nop
    move $v0, $a0
p_done:
    jr $ra
    nop