probe:
    addu $v0, $zero, $zero
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_return
    nop
    lw $t0, 0($a0)
    addiu $a1, $a1, -1
p_next:
    lw $t1, 4($a0)
    addiu $a0, $a0, 4
    slt $t2, $t0, $t1
    addu $v0, $v0, $t2
    addu $t0, $t1, $zero
    addiu $a1, $a1, -1
    bne $a1, $zero, p_next
    nop
p_return:
    jr $ra
    nop