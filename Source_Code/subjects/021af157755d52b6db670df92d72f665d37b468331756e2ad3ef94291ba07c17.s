probe:
    addiu $sp, $sp, -40
    sw $ra, 36($sp)
    sw $s0, 32($sp)
    sw $s1, 28($sp)
    sw $s2, 24($sp)
    sw $s3, 20($sp)
    addu $s0, $a0, $zero
    addu $s1, $a1, $zero
    addu $s2, $zero, $zero
    addu $s3, $zero, $zero
    beq $s1, $zero, p_done
    nop
p_weight:
    lw $a0, 0($s0)
    addiu $s2, $s2, 1
    addu $a1, $s2, $zero
    jal lowmul
    nop
    addu $s3, $s3, $v0
    addiu $s0, $s0, 4
    bne $s2, $s1, p_weight
    nop
p_done:
    addu $v0, $s3, $zero
    lw $ra, 36($sp)
    lw $s0, 32($sp)
    lw $s1, 28($sp)
    lw $s2, 24($sp)
    lw $s3, 20($sp)
    addiu $sp, $sp, 40
    jr $ra
    nop