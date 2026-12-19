probe:
    move $v0, $zero
    beq $a0, $zero, p_done
    nop
p_clear:
    addiu $t0, $a0, -1
    and $a0, $a0, $t0
    addiu $v0, $v0, 1
    bne $a0, $zero, p_clear
    nop
p_done:
    jr $ra
    nop