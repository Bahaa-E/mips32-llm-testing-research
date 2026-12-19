probe:
    move $v0,$zero
p_bits:
    beq $a0,$zero,p_end
    nop
    addiu $t0,$a0,-1
    and $a0,$a0,$t0
    addiu $v0,$v0,1
    b p_bits
    nop
p_end:
    jr $ra
    nop