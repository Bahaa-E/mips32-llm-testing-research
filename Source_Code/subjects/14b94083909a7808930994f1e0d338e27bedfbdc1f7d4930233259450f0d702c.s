probe:
    move $v0, $zero
p_count:
    beq $a0, $zero, p_done
    nop
    addiu $t0, $a0, -1
    and $a0, $a0, $t0
    addiu $v0, $v0, 1
    b p_count
    nop
p_done:
    jr $ra
    nop