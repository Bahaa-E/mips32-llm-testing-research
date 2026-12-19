probe:
    move $v0,$zero
    beq $a1,$zero,p_done
    nop
    li $v0,1
    li $t2,1
    lw $t0,0($a0)
    addiu $a1,$a1,-1
p_loop:
    beq $a1,$zero,p_done
    nop
    lw $t1,4($a0)
    addiu $a0,$a0,4
    slt $t3,$t0,$t1
    bne $t3,$zero,p_rise
    nop
    move $t2,$zero
p_rise:
    addiu $t2,$t2,1
    slt $t3,$v0,$t2
    beq $t3,$zero,p_next
    nop
    move $v0,$t2
p_next:
    move $t0,$t1
    addiu $a1,$a1,-1
    b p_loop
    nop
p_done:
    jr $ra
    nop