probe:
    addiu $sp, $sp, -32
    sw $ra, 28($sp)
    sw $s0, 24($sp)
    sw $s1, 20($sp)
    sw $s2, 16($sp)
    addu $s0, $a0, $zero
    sll $s1, $a1, 2
    addu $s1, $s0, $s1
    addu $s2, $zero, $zero
p_check:
    beq $s0, $s1, p_finish
    nop
    lw $a0, 0($s0)
    addiu $s0, $s0, 4
    jal positive
    nop
    addu $s2, $s2, $v0
    j p_check
    nop
p_finish:
    addu $v0, $s2, $zero
    lw $ra, 28($sp)
    lw $s0, 24($sp)
    lw $s1, 20($sp)
    lw $s2, 16($sp)
    addiu $sp, $sp, 32
    jr $ra
    nop