probe:
    move $v0, $zero
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_done
    nop
    lw $t1, 0($a0)
    addiu $a1, $a1, -1
p_scan:
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    subu $t3, $t1, $t2
    slt $t4, $v0, $t3
    beq $t4, $zero, p_peak
    nop
    move $v0, $t3
p_peak:
    slt $t4, $t1, $t2
    beq $t4, $zero, p_advance
    nop
    move $t1, $t2
p_advance:
    addiu $a1, $a1, -1
    bne $a1, $zero, p_scan
    nop
p_done:
    jr $ra
    nop