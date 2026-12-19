probe:
    move $v0, $zero
    addiu $t0, $zero, 10
    bgez $a0, p_add
    nop
    subu $a0, $zero, $a0
p_add:
    divu $a0, $t0
    mfhi $t1
    mflo $a0
    addu $v0, $v0, $t1
    beq $a0, $zero, p_done
    nop
    divu $a0, $t0
    mfhi $t1
    mflo $a0
    subu $v0, $v0, $t1
    bne $a0, $zero, p_add
    nop
p_done:
    jr $ra
    nop