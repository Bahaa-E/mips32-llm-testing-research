probe:
    addiu $sp, $sp, -32
    sw $ra, 28($sp)
    sw $s0, 24($sp)
    sw $s1, 20($sp)
    sw $s2, 16($sp)
    addu $s0, $a0, $zero
    sll $t0, $a1, 2
    addu $s1, $a0, $t0
    addu $s2, $zero, $zero
    beq $s0, $s1, p_done
    nop
p_item:
    lw $a0, 0($s0)
    addiu $s0, $s0, 4
    jal positive
    nop
    addu $s2, $s2, $v0
    bne $s0, $s1, p_item
    nop
p_done:
    addu $v0, $s2, $zero
    lw $ra, 28($sp)
    lw $s0, 24($sp)
    lw $s1, 20($sp)
    lw $s2, 16($sp)
    addiu $sp, $sp, 32
    jr $ra
    nop