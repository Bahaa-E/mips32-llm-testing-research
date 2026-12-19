probe:
    move $v0,$zero
    beq $a1,$zero,p_done
    nop
    lw $t0,0($a0)
    li $t1,1
    li $v0,1
p_loop:
    addiu $a1,$a1,-1
    beq $a1,$zero,p_done
    nop
    lw $t2,4($a0)
    addiu $a0,$a0,4
    beq $t0,$t2,p_extend
    nop
    move $t0,$t2
    li $t1,1
    b p_loop
    nop
p_extend:
    addiu $t1,$t1,1
    slt $t3,$v0,$t1
    beq $t3,$zero,p_loop
    nop
    move $v0,$t1
    b p_loop
    nop
p_done:
    jr $ra
    nop