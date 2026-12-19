probe:
    sra $t0, $a0, 31
    xor $v0, $a0, $t0
    subu $v0, $v0, $t0
    sra $t1, $a1, 31
    xor $t2, $a1, $t1
    subu $t2, $t2, $t1
p_reduce:
    beq $t2, $zero, p_done
    nop
    divu $v0, $t2
    move $v0, $t2
    mfhi $t2
    j p_reduce
    nop
p_done:
    jr $ra
    nop