probe:
    move $v0,$zero
p_loop:
    addiu $a1,$a1,-1
    blez $a1,p_done
    nop
    lw $t0,0($a0)
    lw $t1,4($a0)
    addiu $a0,$a0,4
    beq $t0,$zero,p_loop
    nop
    beq $t1,$zero,p_loop
    nop
    xor $t2,$t0,$t1
    srl $t2,$t2,31
    addu $v0,$v0,$t2
    b p_loop
    nop
p_done:
    jr $ra
    nop