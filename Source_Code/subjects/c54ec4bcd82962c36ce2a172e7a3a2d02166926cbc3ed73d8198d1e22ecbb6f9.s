probe:
    li $v0,1
    slti $t0,$a1,2
    bne $t0,$zero,p_return
    nop
    lw $t1,0($a0)
    addiu $a1,$a1,-1
p_next:
    lw $t2,4($a0)
    addiu $a0,$a0,4
    slt $t0,$t2,$t1
    bne $t0,$zero,p_fail
    nop
    move $t1,$t2
    addiu $a1,$a1,-1
    bne $a1,$zero,p_next
    nop
p_return:
    jr $ra
    nop
p_fail:
    move $v0,$zero
    jr $ra
    nop