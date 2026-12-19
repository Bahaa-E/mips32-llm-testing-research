probe:
    addu $v0, $zero, $zero
    addu $t0, $a0, $zero
    beq $a1, $zero, p_done
    nop
p_outer:
    lw $t1, 0($t0)
    addu $t2, $a0, $zero
p_search:
    beq $t2, $t0, p_unique
    nop
    lw $t3, 0($t2)
    addiu $t2, $t2, 4
    beq $t3, $t1, p_advance
    nop
    beq $zero, $zero, p_search
    nop
p_unique:
    addiu $v0, $v0, 1
p_advance:
    addiu $t0, $t0, 4
    addiu $a1, $a1, -1
    bne $a1, $zero, p_outer
    nop
p_done:
    jr $ra
    nop