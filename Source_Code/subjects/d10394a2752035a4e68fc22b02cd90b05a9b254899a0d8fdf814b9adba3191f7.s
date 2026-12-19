probe:
    sra $t0,$a0,31
    xor $t1,$a0,$t0
    subu $t1,$t1,$t0
    li $t2,10
    move $t3,$zero
    move $v0,$zero
p_digit:
    divu $t1,$t2
    mfhi $t4
    mflo $t1
    xor $t4,$t4,$t3
    subu $t4,$t4,$t3
    addu $v0,$v0,$t4
    nor $t3,$t3,$zero
    bne $t1,$zero,p_digit
    nop
    jr $ra
    nop