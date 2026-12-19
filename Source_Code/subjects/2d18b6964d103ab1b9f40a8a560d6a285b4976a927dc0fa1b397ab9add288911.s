probe:
    move $v0,$zero
    li $t0,10
    move $t1,$zero
    bgez $a0,p_loop
    nop
    subu $a0,$zero,$a0
p_loop:
    divu $a0,$t0
    mfhi $t2
    mflo $a0
    xor $t2,$t2,$t1
    subu $t2,$t2,$t1
    addu $v0,$v0,$t2
    nor $t1,$t1,$zero
    bne $a0,$zero,p_loop
    nop
    jr $ra
    nop