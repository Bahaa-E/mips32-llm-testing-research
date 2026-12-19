probe:
    move $v0,$zero
    move $t0,$zero
p_loop:
    beq $a1,$zero,p_done
    nop
    lw $t1,0($a0)
    addiu $a0,$a0,4
    addiu $a1,$a1,-1
    addu $t0,$t0,$t1
    bgez $t0,p_compare
    nop
    move $t0,$zero
    b p_loop
    nop
p_compare:
    slt $t2,$v0,$t0
    beq $t2,$zero,p_loop
    nop
    move $v0,$t0
    b p_loop
    nop
p_done:
    jr $ra
    nop