probe:
    addu $v0, $zero, $zero
    addu $t0, $a0, $zero
    sll $t1, $a1, 2
    addu $t1, $a0, $t1
p_outer:
    beq $t0, $t1, p_exit
    nop
    lw $t2, 0($t0)
    addu $t3, $a0, $zero
p_scan:
    beq $t3, $t0, p_unique
    nop
    lw $t4, 0($t3)
    addiu $t3, $t3, 4
    bne $t4, $t2, p_scan
    nop
    j p_advance
    nop
p_unique:
    addiu $v0, $v0, 1
p_advance:
    addiu $t0, $t0, 4
    j p_outer
    nop
p_exit:
    jr $ra
    nop