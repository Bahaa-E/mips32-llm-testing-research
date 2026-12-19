probe:
    move $v0,$zero
    move $t0,$zero
p_loop:
    beq $a1,$zero,p_end
    nop
    lw $t1,0($a0)
    addiu $a0,$a0,4
    addu $t0,$t0,$t1
    addiu $a1,$a1,-1
    bltz $t0,p_reset
    nop
    slt $t2,$v0,$t0
    beq $t2,$zero,p_loop
    nop
    move $v0,$t0
    b p_loop
    nop
p_reset:
    move $t0,$zero
    b p_loop
    nop
p_end:
    jr $ra
    nop