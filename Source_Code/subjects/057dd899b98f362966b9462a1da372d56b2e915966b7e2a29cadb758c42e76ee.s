probe:
    slt $t0, $a1, $a0
    beq $t0, $zero, p_ordered
    nop
    addu $t1, $a0, $zero
    addu $a0, $a1, $zero
    addu $a1, $t1, $zero
p_ordered:
    addu $v0, $a0, $zero
    slt $t0, $a2, $a0
    bne $t0, $zero, p_return
    nop
    addu $v0, $a1, $zero
    slt $t0, $a2, $a1
    beq $t0, $zero, p_return
    nop
    addu $v0, $a2, $zero
p_return:
    jr $ra
    nop