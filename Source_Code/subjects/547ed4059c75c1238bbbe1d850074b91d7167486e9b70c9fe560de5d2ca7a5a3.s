probe:
    addu $v0, $zero, $zero
p_count:
    beq $a0, $zero, p_done
    nop
    addiu $t0, $a0, -1
    and $a0, $a0, $t0
    addiu $v0, $v0, 1
    beq $zero, $zero, p_count
    nop
p_done:
    jr $ra
    nop