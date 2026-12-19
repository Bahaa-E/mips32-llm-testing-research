probe:
    move $v0, $a1
    slt $t0, $a0, $a1
    bne $t0, $zero, p_done
    nop
    move $v0, $a2
    slt $t0, $a2, $a0
    bne $t0, $zero, p_done
    nop
    move $v0, $a0
p_done:
    jr $ra
    nop