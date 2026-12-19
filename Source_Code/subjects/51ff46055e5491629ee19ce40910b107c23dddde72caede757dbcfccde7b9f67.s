probe:
    move $v0, $zero
    beq $a1, $zero, p_end
    nop
    lw $t0, 0($a0)
    addiu $v0, $zero, 1
    move $t1, $v0
    addiu $a1, $a1, -1
p_loop:
    beq $a1, $zero, p_end
    nop
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    slt $t3, $t0, $t2
    beq $t3, $zero, p_reset
    nop
    addiu $t1, $t1, 1
    slt $t4, $v0, $t1
    beq $t4, $zero, p_step
    nop
    move $v0, $t1
    j p_step
    nop
p_reset:
    addiu $t1, $zero, 1
p_step:
    move $t0, $t2
    addiu $a1, $a1, -1
    j p_loop
    nop
p_end:
    jr $ra
    nop