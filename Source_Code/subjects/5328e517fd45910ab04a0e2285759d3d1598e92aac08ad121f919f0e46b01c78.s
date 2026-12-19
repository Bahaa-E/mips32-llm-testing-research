probe:
    move $v0, $zero
    beq $a2, $zero, p_done
    nop
p_loop:
    lw $t0, 0($a0)
    lw $t1, 0($a1)
    addiu $a0, $a0, 4
    addiu $a1, $a1, 4
    bne $t0, $t1, p_decide
    nop
    addiu $a2, $a2, -1
    bne $a2, $zero, p_loop
    nop
p_done:
    jr $ra
    nop
p_decide:
    slt $t2, $t0, $t1
    slt $t3, $t1, $t0
    subu $v0, $t3, $t2
    jr $ra
    nop