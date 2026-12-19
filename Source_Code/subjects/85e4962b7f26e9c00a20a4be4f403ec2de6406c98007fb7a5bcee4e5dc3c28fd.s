probe:
    addu $t0, $a0, $zero
    addu $t1, $a1, $zero
    slt $t2, $a1, $a0
    beq $t2, $zero, p_ordered
    nop
    addu $t0, $a1, $zero
    addu $t1, $a0, $zero
p_ordered:
    addu $v0, $t0, $zero
    slt $t2, $a2, $t0
    bne $t2, $zero, p_done
    nop
    addu $v0, $t1, $zero
    slt $t2, $t1, $a2
    bne $t2, $zero, p_done
    nop
    addu $v0, $a2, $zero
p_done:
    jr $ra
    nop