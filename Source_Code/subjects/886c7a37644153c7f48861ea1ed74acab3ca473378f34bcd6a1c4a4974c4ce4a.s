probe:
    move $v0,$zero
    beq $a1,$zero,p_done
    nop
    lw $t0,0($a0)
    move $t2,$zero
p_loop:
    lw $t1,0($a0)
    addiu $a0,$a0,4
    beq $t0,$t1,p_extend
    nop
    move $t2,$zero
p_extend:
    addiu $t2,$t2,1
    slt $t3,$v0,$t2
    beq $t3,$zero,p_next
    nop
    move $v0,$t2
p_next:
    move $t0,$t1
    addiu $a1,$a1,-1
    bne $a1,$zero,p_loop
    nop
p_done:
    jr $ra
    nop