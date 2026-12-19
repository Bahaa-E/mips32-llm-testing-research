probe:
    move $v0, $zero
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_done
    nop
    lw $t1, 0($a0)
    addiu $a1, $a1, -1
p_step:
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    slt $t3, $t1, $t2
    addu $v0, $v0, $t3
    move $t1, $t2
    addiu $a1, $a1, -1
    bne $a1, $zero, p_step
    nop
p_done:
    jr $ra
    nop