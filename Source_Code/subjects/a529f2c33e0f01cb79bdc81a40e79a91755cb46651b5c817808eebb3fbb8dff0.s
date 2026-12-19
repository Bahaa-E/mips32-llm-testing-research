probe:
    addiu $sp, $sp, -40
    sw $ra, 36($sp)
    sw $s0, 32($sp)
    sw $s1, 28($sp)
    sw $s2, 24($sp)
    sw $s3, 20($sp)
    move $s0, $a0
    move $s1, $a1
    move $s2, $zero
    move $s3, $zero
    beq $s1, $zero, p_finish
    nop
p_item:
    addiu $s2, $s2, 1
    lw $a0, 0($s0)
    move $a1, $s2
    jal lowmul
    nop
    addu $s3, $s3, $v0
    addiu $s0, $s0, 4
    bne $s2, $s1, p_item
    nop
p_finish:
    move $v0, $s3
    lw $ra, 36($sp)
    lw $s0, 32($sp)
    lw $s1, 28($sp)
    lw $s2, 24($sp)
    lw $s3, 20($sp)
    addiu $sp, $sp, 40
    jr $ra
    nop