probe:
    move $v0,$zero
p_loop:
    beq $a1,$zero,p_end
    nop
    lw $t0,0($a0)
    addiu $a0,$a0,4
    addu $v0,$v0,$t0
    addiu $a1,$a1,-1
    j p_loop
    nop
p_end:
    jr $ra
    nop