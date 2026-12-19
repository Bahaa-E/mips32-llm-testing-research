probe:
    move $t0, $a0
    move $t1, $a1
    slt $t2, $a1, $a0
    beq $t2, $zero, p_ordered
    nop
    move $t0, $a1
    move $t1, $a0
p_ordered:
    slt $t2, $a2, $t0
    move $v0, $t0
    bne $t2, $zero, p_done
    nop
    slt $t2, $t1, $a2
    move $v0, $t1
    bne $t2, $zero, p_done
    nop
    move $v0, $a2
p_done:
    jr $ra
    nop