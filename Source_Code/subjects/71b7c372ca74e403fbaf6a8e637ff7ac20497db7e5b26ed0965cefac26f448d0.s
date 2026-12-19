probe:
    bgez $a0,p_start
    nop
    subu $a0,$zero,$a0
p_start:
    move $v0,$zero
    li $t0,10
p_pair:
    divu $a0,$t0
    mfhi $t1
    mflo $a0
    addu $v0,$v0,$t1
    nop
    divu $a0,$t0
    mfhi $t2
    mflo $a0
    subu $v0,$v0,$t2
    bne $a0,$zero,p_pair
    nop
    jr $ra
    nop