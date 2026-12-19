probe:
    move $v0, $zero
    beq $a1, $zero, p_done
    nop
    lw $t0, 0($a0)
    addiu $v0, $zero, 1
    move $t1, $v0
p_loop:
    addiu $a1, $a1, -1
    beq $a1, $zero, p_done
    nop
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    bne $t2, $t0, p_reset
    nop
    addiu $t1, $t1, 1
    slt $t3, $v0, $t1
    beq $t3, $zero, p_loop
    nop
    move $v0, $t1
    b p_loop
    nop
p_reset:
    move $t0, $t2
    addiu $t1, $zero, 1
    b p_loop
    nop
p_done:
    jr $ra
    nop