probe:
    addu $v0, $zero, $zero
    beq $a2, $zero, p_done
    nop
p_pair:
    lw $t0, 0($a0)
    lw $t1, 0($a1)
    addiu $a0, $a0, 4
    bne $t0, $t1, p_different
    nop
    addiu $a1, $a1, 4
    addiu $a2, $a2, -1
    bne $a2, $zero, p_pair
    nop
    jr $ra
    nop
p_different:
    slt $t2, $t0, $t1
    slt $t3, $t1, $t0
    subu $v0, $t3, $t2
p_done:
    jr $ra
    nop