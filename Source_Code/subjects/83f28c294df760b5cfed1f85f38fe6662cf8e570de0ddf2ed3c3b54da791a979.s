probe:
    sra $t0,$a0,31
    xor $a0,$a0,$t0
    subu $a0,$a0,$t0
    li $t1,10
    move $v0,$zero
p_pair:
    divu $a0,$t1
    mfhi $t2
    mflo $a0
    addu $v0,$v0,$t2
    nop
    divu $a0,$t1
    mfhi $t2
    mflo $a0
    subu $v0,$v0,$t2
    bne $a0,$zero,p_pair
    nop
    jr $ra
    nop