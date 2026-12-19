probe:
    move $v0,$zero
    beq $a1,$zero,p_done
    nop
    lw $t0,0($a0)
p_loop:
    addiu $a1,$a1,-1
    beq $a1,$zero,p_done
    nop
    addiu $a0,$a0,4
    lw $t1,0($a0)
    nop
    subu $t2,$t0,$t1
    slt $t3,$v0,$t2
    beq $t3,$zero,p_peak
    nop
    move $v0,$t2
p_peak:
    slt $t3,$t0,$t1
    beq $t3,$zero,p_loop
    nop
    move $t0,$t1
    j p_loop
    nop
p_done:
    jr $ra
    nop