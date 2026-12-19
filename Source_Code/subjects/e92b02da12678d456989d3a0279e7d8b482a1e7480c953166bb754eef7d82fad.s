probe:
    sra $t0, $a0, 31
    xor $t1, $a0, $t0
    subu $t1, $t1, $t0
    addiu $t2, $zero, 10
    addu $t3, $zero, $zero
    addu $v0, $zero, $zero
p_digits:
    divu $t1, $t2
    mflo $t1
    mfhi $t4
    xor $t4, $t4, $t3
    subu $t4, $t4, $t3
    addu $v0, $v0, $t4
    nor $t3, $t3, $zero
    bne $t1, $zero, p_digits
    nop
    jr $ra
    nop