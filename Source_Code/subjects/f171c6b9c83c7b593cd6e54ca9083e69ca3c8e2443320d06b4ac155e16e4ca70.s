probe:
    move $v0,$zero
p_loop:
    beq $a2,$zero,p_end
    nop
    lw $t0,0($a0)
    lw $t1,0($a1)
    addiu $a0,$a0,4
    addiu $a1,$a1,4
    addiu $a2,$a2,-1
    bne $t0,$t1,p_loop
    nop
    addiu $v0,$v0,1
    j p_loop
    nop
p_end:
    jr $ra
    nop