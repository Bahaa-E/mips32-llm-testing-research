probe:
    addu $v0, $zero, $zero
    sltiu $t0, $a1, 2
    bne $t0, $zero, p_done
    nop
    lw $t0, 0($a0)
    addiu $a1, $a1, -1
p_scan:
    lw $t1, 4($a0)
    addiu $a0, $a0, 4
    subu $t2, $t0, $t1
    slt $t3, $v0, $t2
    beq $t3, $zero, p_peak
    nop
    addu $v0, $t2, $zero
p_peak:
    slt $t4, $t0, $t1
    beq $t4, $zero, p_next
    nop
    addu $t0, $t1, $zero
p_next:
    addiu $a1, $a1, -1
    bne $a1, $zero, p_scan
    nop
p_done:
    jr $ra
    nop