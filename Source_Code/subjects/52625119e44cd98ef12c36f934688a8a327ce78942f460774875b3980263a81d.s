probe:
    slt $t0, $a1, $a0
    beq $t0, $zero, p_ordered
    nop
    move $t1, $a0
    move $a0, $a1
    move $a1, $t1
p_ordered:
    move $v0, $a0
    slt $t0, $a2, $a0
    bne $t0, $zero, p_done
    nop
    move $v0, $a1
    slt $t0, $a1, $a2
    bne $t0, $zero, p_done
    nop
    move $v0, $a2
p_done:
    jr $ra
    nop