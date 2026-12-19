probe:
    addu $v0, $zero, $zero
    beq $a1, $zero, p_done
    nop
    lw $t0, 0($a0)
    addiu $v0, $zero, 1
    addiu $t1, $zero, 1
    addiu $a1, $a1, -1
p_scan:
    beq $a1, $zero, p_done
    nop
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    slt $t3, $t0, $t2
    bne $t3, $zero, p_extend
    nop
    addu $t1, $zero, $zero
p_extend:
    addiu $t1, $t1, 1
    slt $t4, $v0, $t1
    beq $t4, $zero, p_next
    nop
    addu $v0, $t1, $zero
p_next:
    addu $t0, $t2, $zero
    addiu $a1, $a1, -1
    beq $zero, $zero, p_scan
    nop
p_done:
    jr $ra
    nop