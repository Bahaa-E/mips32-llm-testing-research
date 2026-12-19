probe:
    li $v0, 1
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_done
    nop
    lw $t1, 0($a0)
    addiu $a1, $a1, -1
p_next:
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    slt $t3, $t2, $t1
    bne $t3, $zero, p_false
    nop
    move $t1, $t2
    addiu $a1, $a1, -1
    bne $a1, $zero, p_next
    nop
    jr $ra
    nop
p_false:
    move $v0, $zero
p_done:
    jr $ra
    nop