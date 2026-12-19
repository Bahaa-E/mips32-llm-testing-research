probe:
    li $v0,1
    slti $t0,$a1,2
    bne $t0,$zero,p_done
    nop
    lw $t0,0($a0)
    addiu $a1,$a1,-1
p_loop:
    lw $t1,4($a0)
    addiu $a0,$a0,4
    slt $t2,$t1,$t0
    bne $t2,$zero,p_fail
    nop
    move $t0,$t1
    addiu $a1,$a1,-1
    bne $a1,$zero,p_loop
    nop
    jr $ra
    nop
p_fail:
    move $v0,$zero
p_done:
    jr $ra
    nop