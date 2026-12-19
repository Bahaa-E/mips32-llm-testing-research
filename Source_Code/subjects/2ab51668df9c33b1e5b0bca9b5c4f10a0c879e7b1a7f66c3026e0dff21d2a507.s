probe:
    sltu $t0, $a0, $a1
    bne  $t0, $zero, p_neg
    nop
    sltu $t1, $a1, $a0
    beq  $t1, $zero, p_zero
    nop
p_pos:
    li   $v0, 1
    jr   $ra
    nop
p_neg:
    li   $v0, -1
    jr   $ra
    nop
p_zero:
    li   $v0, 0
    jr   $ra
    nop