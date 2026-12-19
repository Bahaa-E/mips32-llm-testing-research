probe:
    sra $t0, $a0, 31
    xor $t1, $a0, $t0
    subu $t1, $t1, $t0
    addiu $t2, $zero, 10
    addu $v0, $zero, $zero
p_pair:
    divu $t1, $t2
    mfhi $t3
    mflo $t1
    addu $v0, $v0, $t3
    beq $t1, $zero, p_done
    nop
    divu $t1, $t2
    mfhi $t3
    mflo $t1
    subu $v0, $v0, $t3
    bne $t1, $zero, p_pair
    nop
p_done:
    jr $ra
    nop