probe:
    sltu $t0, $a0, $a1          # $t0 = 1 if x < y (unsigned)
    sltu $t1, $a1, $a0          # $t1 = 1 if y < x (unsigned)
    bne  $t0, $zero, p_less     # x < y ?
    nop
    bne  $t1, $zero, p_greater  # x > y ?
    nop
    li   $v0, 0                 # x == y
    jr   $ra
    nop
p_less:
    li   $v0, -1                # x < y
    jr   $ra
    nop
p_greater:
    li   $v0, 1                 # x > y
    jr   $ra
    nop