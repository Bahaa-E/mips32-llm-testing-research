probe:
    move $v0, $zero
    move $t0, $a0
    sll $t1, $a1, 2
    addu $t1, $a0, $t1
p_outer:
    beq $t0, $t1, p_done
    nop
    lw $t2, 0($t0)
    move $t3, $a0
p_scan:
    beq $t3, $t0, p_new
    nop
    lw $t4, 0($t3)
    addiu $t3, $t3, 4
    bne $t4, $t2, p_scan
    nop
    j p_advance
    nop
p_new:
    addiu $v0, $v0, 1
p_advance:
    addiu $t0, $t0, 4
    j p_outer
    nop
p_done:
    jr $ra
    nop