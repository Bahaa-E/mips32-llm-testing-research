probe:
    addiu $v0, $zero, 1
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_exit
    nop
    lw $t1, 0($a0)
    addiu $a1, $a1, -1
p_pair:
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    slt $t3, $t2, $t1
    bne $t3, $zero, p_drop
    nop
    addu $t1, $t2, $zero
    addiu $a1, $a1, -1
    bne $a1, $zero, p_pair
    nop
p_exit:
    jr $ra
    nop
p_drop:
    addu $v0, $zero, $zero
    jr $ra
    nop