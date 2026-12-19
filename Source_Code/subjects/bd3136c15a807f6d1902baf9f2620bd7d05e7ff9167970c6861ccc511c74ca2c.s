probe:
    slt $t0,$a0,$a1
    subu $v0,$a0,$a1
    beq $t0,$zero,p_ret
    nop
    subu $v0,$zero,$v0
p_ret:
    jr $ra
    nop