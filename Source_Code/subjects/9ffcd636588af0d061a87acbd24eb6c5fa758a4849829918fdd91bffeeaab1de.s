probe:
    # Unsigned compare: x in $a0, y in $a1
    sltu $t0, $a0, $a1          # $t0 = 1 if x < y (unsigned)
    sltu $t1, $a1, $a0          # $t1 = 1 if y < x (unsigned)

    beq  $t0, $zero, p_check_greater
    nop
    # x < y  ->  return -1
    li   $v0, -1
    jr   $ra
    nop

p_check_greater:
    beq  $t1, $zero, p_equal
    nop
    # y < x  ->  return 1
    li   $v0, 1
    jr   $ra
    nop

p_equal:
    # x == y  ->  return 0
    li   $v0, 0
    jr   $ra
    nop