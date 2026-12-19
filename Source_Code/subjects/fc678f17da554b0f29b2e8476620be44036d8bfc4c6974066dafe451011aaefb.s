probe:
    sra $t0, $a0, 31
    xor $v0, $a0, $t0
    subu $v0, $v0, $t0
    sra $t0, $a1, 31
    xor $t1, $a1, $t0
    subu $t1, $t1, $t0
p_gcd:
    beq $t1, $zero, p_done
    nop
    divu $v0, $t1
    mfhi $t2
    addu $v0, $t1, $zero
    addu $t1, $t2, $zero
    beq $zero, $zero, p_gcd
    nop
p_done:
    jr $ra
    nop