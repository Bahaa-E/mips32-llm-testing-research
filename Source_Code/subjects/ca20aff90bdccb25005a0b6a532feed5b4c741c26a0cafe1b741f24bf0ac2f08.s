probe:
    move $v0,$a1
    slt $t0,$a0,$a1
    bne $t0,$zero,p_ret
    nop
    move $v0,$a2
    slt $t1,$a2,$a0
    bne $t1,$zero,p_ret
    nop
    move $v0,$a0
p_ret:
    jr $ra
    nop