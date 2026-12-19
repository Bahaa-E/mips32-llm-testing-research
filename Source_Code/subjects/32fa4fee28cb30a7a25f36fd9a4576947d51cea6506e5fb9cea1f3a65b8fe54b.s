probe:
    bgez $a0,p_start
    nop
    subu $a0,$zero,$a0
p_start:
    li $t0,10
    move $v0,$zero
p_pair:
    divu $a0,$t0
    mfhi $t1
    mflo $a0
    addu $v0,$v0,$t1
    beq $a0,$zero,p_done
    nop
    divu $a0,$t0
    mfhi $t2
    mflo $a0
    subu $v0,$v0,$t2
    bne $a0,$zero,p_pair
    nop
p_done:
    jr $ra
    nop