probe:
    addiu $v0, $zero, 32
    beq $a0, $zero, p_done
    nop
    addu $v0, $zero, $zero
p_scan:
    andi $t0, $a0, 1
    bne $t0, $zero, p_done
    nop
    srl $a0, $a0, 1
    addiu $v0, $v0, 1
    beq $zero, $zero, p_scan
    nop
p_done:
    jr $ra
    nop