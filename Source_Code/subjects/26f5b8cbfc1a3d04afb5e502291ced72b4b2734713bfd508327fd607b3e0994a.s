probe:
    move $v0, $zero
    addiu $a1, $a1, -1
    blez $a1, p_done
    nop
    lw $t0, 0($a0)
p_next:
    lw $t1, 4($a0)
    addiu $a0, $a0, 4
    subu $t2, $t0, $t1
    slt $t3, $v0, $t2
    beq $t3, $zero, p_peak
    nop
    move $v0, $t2
p_peak:
    slt $t3, $t0, $t1
    beq $t3, $zero, p_advance
    nop
    move $t0, $t1
p_advance:
    addiu $a1, $a1, -1
    bne $a1, $zero, p_next
    nop
p_done:
    jr $ra
    nop