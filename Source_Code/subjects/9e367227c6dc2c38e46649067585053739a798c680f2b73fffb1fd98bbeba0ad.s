probe:
    addiu $t0, $zero, 32
    move $v0, $zero
p_bit:
    andi $t1, $a0, 1
    sll $v0, $v0, 1
    or $v0, $v0, $t1
    srl $a0, $a0, 1
    addiu $t0, $t0, -1
    bne $t0, $zero, p_bit
    nop
    jr $ra
    nop