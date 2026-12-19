probe:
    move $v0, $zero
    beq $a1, $zero, p_end
    nop
    lw $t0, 0($a0)
    li $v0, 1
    li $t1, 1
p_step:
    addiu $a1, $a1, -1
    beq $a1, $zero, p_end
    nop
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    beq $t2, $t0, p_extend
    nop
    move $t0, $t2
    li $t1, 1
    j p_step
    nop
p_extend:
    addiu $t1, $t1, 1
    slt $t3, $v0, $t1
    beq $t3, $zero, p_step
    nop
    move $v0, $t1
    j p_step
    nop
p_end:
    jr $ra
    nop