probe:
    # Unsigned 32-bit compare: x = $a0, y = $a1
    # $t0 = 1 when x <u y ; $t1 = 1 when y <u x
    sltu $t0, $a0, $a1
    sltu $t1, $a1, $a0
    li   $v0, 0                 # default result: equal
    bne  $t0, $zero, p_less     # x < y  -> -1
    nop
    bne  $t1, $zero, p_greater  # y < x  -> +1
    nop
    jr   $ra                    # x == y -> 0
    nop
p_less:
    li   $v0, -1
    jr   $ra
    nop
p_greater:
    li   $v0, 1
    jr   $ra
    nop