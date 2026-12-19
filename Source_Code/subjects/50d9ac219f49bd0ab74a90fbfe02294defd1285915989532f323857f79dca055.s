probe:
    addiu $v0, $zero, 1
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_done
    nop
    lw $t1, 0($a0)
    addiu $a1, $a1, -1
p_compare:
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    slt $t0, $t2, $t1
    bne $t0, $zero, p_descent
    nop
    move $t1, $t2
    addiu $a1, $a1, -1
    bne $a1, $zero, p_compare
    nop
    jr $ra
    nop
p_descent:
    move $v0, $zero
p_done:
    jr $ra
    nop