probe:
    addu $v0, $zero, $zero
    beq $a0, $zero, p_end
    nop
p_count:
    addiu $t0, $a0, -1
    and $a0, $a0, $t0
    addiu $v0, $v0, 1
    bne $a0, $zero, p_count
    nop
p_end:
    jr $ra
    nop