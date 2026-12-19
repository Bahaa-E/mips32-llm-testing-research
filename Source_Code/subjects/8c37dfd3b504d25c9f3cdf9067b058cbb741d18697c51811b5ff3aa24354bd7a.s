probe:
    move $v0,$zero
    li $t0,10
    bgez $a0,p_plus
    nop
    subu $a0,$zero,$a0
p_plus:
    divu $a0,$t0
    mfhi $t1
    mflo $a0
    addu $v0,$v0,$t1
    nop
    divu $a0,$t0
    mfhi $t1
    mflo $a0
    subu $v0,$v0,$t1
    bne $a0,$zero,p_plus
    nop
    jr $ra
    nop