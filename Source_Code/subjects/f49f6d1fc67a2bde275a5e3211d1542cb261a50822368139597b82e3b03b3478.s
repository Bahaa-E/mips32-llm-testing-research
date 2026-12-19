probe:
    slt $t0,$a0,$a1
    bne $t0,$zero,p_low
    nop
    slt $t0,$a2,$a0
    bne $t0,$zero,p_high
    nop
    move $v0,$a0
    jr $ra
    nop
p_low:
    move $v0,$a1
    jr $ra
    nop
p_high:
    move $v0,$a2
    jr $ra
    nop