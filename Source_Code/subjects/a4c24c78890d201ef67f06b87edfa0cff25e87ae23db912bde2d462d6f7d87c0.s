probe:
    addiu $sp, $sp, -32
    sw $s0, 16($sp)
    sw $s1, 20($sp)
    sw $s2, 24($sp)
    sw $ra, 28($sp)
    move $s0, $a0
    sll $s1, $a1, 2
    addu $s1, $s0, $s1
    move $s2, $zero
p_loop:
    beq $s0, $s1, p_finish
    nop
    lw $a0, 0($s0)
    addiu $s0, $s0, 4
    jal positive
    nop
    addu $s2, $s2, $v0
    b p_loop
    nop
p_finish:
    move $v0, $s2
    lw $ra, 28($sp)
    lw $s2, 24($sp)
    lw $s1, 20($sp)
    lw $s0, 16($sp)
    addiu $sp, $sp, 32
    jr $ra
    nop