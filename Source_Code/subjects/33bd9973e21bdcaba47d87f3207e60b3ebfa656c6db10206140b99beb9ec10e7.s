probe:
    move $v0,$a1
    slt $t0,$a0,$a1
    bne $t0,$zero,p_end
    nop
    move $v0,$a2
    slt $t0,$a2,$a0
    bne $t0,$zero,p_end
    nop
    move $v0,$a0
p_end:
    jr $ra
    nop