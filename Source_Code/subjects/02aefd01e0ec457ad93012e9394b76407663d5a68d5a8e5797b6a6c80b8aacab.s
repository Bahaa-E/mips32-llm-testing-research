probe:
    addiu $sp, $sp, -32
    sw $ra, 28($sp)
    sw $s0, 24($sp)
    sw $s1, 20($sp)
    sw $s2, 16($sp)
    move $s0, $a0
    move $s1, $a1
    move $s2, $zero
    beq $s1, $zero, p_finish
    nop
p_loop:
    lw $a0, 0($s0)
    addiu $s0, $s0, 4
    jal magnitude
    nop
    addu $s2, $s2, $v0
    addiu $s1, $s1, -1
    bne $s1, $zero, p_loop
    nop
p_finish:
    move $v0, $s2
    lw $ra, 28($sp)
    lw $s0, 24($sp)
    lw $s1, 20($sp)
    lw $s2, 16($sp)
    addiu $sp, $sp, 32
    jr $ra
    nop