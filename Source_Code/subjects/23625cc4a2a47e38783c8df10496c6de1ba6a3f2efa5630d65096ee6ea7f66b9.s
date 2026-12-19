probe:
    move $v0,$a0
    slt $t0,$a0,$a1
    beq $t0,$zero,p_high
    nop
    move $v0,$a1
p_high:
    slt $t1,$a2,$v0
    beq $t1,$zero,p_done
    nop
    move $v0,$a2
p_done:
    jr $ra
    nop