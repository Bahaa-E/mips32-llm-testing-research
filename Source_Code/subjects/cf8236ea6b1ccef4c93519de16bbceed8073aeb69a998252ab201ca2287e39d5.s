probe:
    bgez $a0,p_start
    nop
    subu $a0,$zero,$a0
p_start:
    li $t0,10
    move $v0,$zero
p_digits:
    divu $a0,$t0
    mflo $a0
    addiu $v0,$v0,1
    bne $a0,$zero,p_digits
    nop
    jr $ra
    nop