probe:
    move $v0, $zero
p_compare:
    beq $a2, $zero, p_return
    nop
    lw $t0, 0($a0)
    lw $t1, 0($a1)
    addiu $a2, $a2, -1
    bne $t0, $t1, p_decide
    nop
    addiu $a0, $a0, 4
    addiu $a1, $a1, 4
    j p_compare
    nop
p_decide:
    slt $t2, $t0, $t1
    sll $t2, $t2, 1
    li $v0, 1
    subu $v0, $v0, $t2
p_return:
    jr $ra
    nop