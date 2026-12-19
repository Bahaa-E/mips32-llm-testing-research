probe:
    sltu $t0, $a0, $a1
    sltu $t1, $a1, $a0
    movn $v0, $t0, $t0
    movn $v0, $t1, $t1
    li   $v0, 0
    jr   $ra
    nop