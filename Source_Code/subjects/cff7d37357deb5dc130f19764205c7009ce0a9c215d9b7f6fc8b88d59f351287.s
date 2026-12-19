probe:
    sltu $t0, $a0, $a1        # $t0 = 1 if x < y (unsigned)
    seq  $t1, $a0, $a1        # $t1 = 1 if x == y
    bne  $t0, $zero, p_less   # x < y  -> return -1
    nop
    bne  $t1, $zero, p_equal  # x == y -> return 0
    nop
    li   $v0, 1               # x > y  -> return 1
    jr   $ra
    nop
p_less:
    li   $v0, -1
    jr   $ra
    nop
p_equal:
    li   $v0, 0
    jr   $ra
    nop