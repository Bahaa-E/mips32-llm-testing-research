probe:
    move $v0, $zero
    beq $a1, $zero, p_done
    nop
    lw $t0, 0($a0)
    addiu $t1, $zero, 1
    move $v0, $t1
    addiu $a1, $a1, -1
p_scan:
    beq $a1, $zero, p_done
    nop
    lw $t2, 4($a0)
    addiu $a0, $a0, 4
    beq $t0, $t2, p_extend
    nop
    move $t1, $zero
p_extend:
    addiu $t1, $t1, 1
    slt $t3, $v0, $t1
    beq $t3, $zero, p_next
    nop
    move $v0, $t1
p_next:
    move $t0, $t2
    addiu $a1, $a1, -1
    j p_scan
    nop
p_done:
    jr $ra
    nop