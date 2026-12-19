probe:
    move $v0, $zero
    move $t0, $a0
p_outer:
    beq $a1, $zero, p_done
    nop
    lw $t1, 0($t0)
    move $t2, $a0
p_search:
    beq $t2, $t0, p_new
    nop
    lw $t3, 0($t2)
    addiu $t2, $t2, 4
    beq $t3, $t1, p_advance
    nop
    b p_search
    nop
p_new:
    addiu $v0, $v0, 1
p_advance:
    addiu $t0, $t0, 4
    addiu $a1, $a1, -1
    b p_outer
    nop
p_done:
    jr $ra
    nop