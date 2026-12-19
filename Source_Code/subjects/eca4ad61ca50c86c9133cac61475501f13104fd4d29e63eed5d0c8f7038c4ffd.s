probe:
    li   $v0, 1
    blt  $a0, $a1, p_neg
    nop
    bne  $a0, $a1, p_ret
    nop
    li   $v0, 0
    b    p_ret
    nop
p_neg:
    li   $v0, -1
p_ret:
    jr   $ra
    nop