probe:
    move $v0, $a0
    slt $t0, $a0, $a1
    beq $t0, $zero, p_upper
    nop
    move $v0, $a1
    jr $ra
    nop
p_upper:
    slt $t0, $a2, $a0
    beq $t0, $zero, p_done
    nop
    move $v0, $a2
p_done:
    jr $ra
    nop