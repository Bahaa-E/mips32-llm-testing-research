probe:
    move $v0, $zero
    addiu $a1, $a1, -1
    blez $a1, p_done
    nop
    lw $t0, 0($a0)
    addiu $a0, $a0, 4
p_scan:
    lw $t1, 0($a0)
    addiu $a0, $a0, 4
    subu $t2, $t0, $t1
    slt $t3, $v0, $t2
    beq $t3, $zero, p_peak
    nop
    move $v0, $t2
p_peak:
    slt $t4, $t0, $t1
    beq $t4, $zero, p_next
    nop
    move $t0, $t1
p_next:
    addiu $a1, $a1, -1
    bne $a1, $zero, p_scan
    nop
p_done:
    jr $ra
    nop