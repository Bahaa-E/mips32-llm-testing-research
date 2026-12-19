probe:
    move $v0, $zero
    move $t0, $zero
    beq $a1, $zero, p_done
    nop
p_scan:
    lw $t1, 0($a0)
    addiu $a0, $a0, 4
    addu $t0, $t0, $t1
    bgez $t0, p_check
    nop
    move $t0, $zero
p_check:
    slt $t2, $v0, $t0
    beq $t2, $zero, p_step
    nop
    move $v0, $t0
p_step:
    addiu $a1, $a1, -1
    bne $a1, $zero, p_scan
    nop
p_done:
    jr $ra
    nop