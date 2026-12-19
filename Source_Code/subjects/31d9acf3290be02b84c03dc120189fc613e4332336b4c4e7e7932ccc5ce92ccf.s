probe:
    sltu $t0, $a0, $a1      # $t0 = 1 if x < y (unsigned)
    sltu $t1, $a1, $a0      # $t1 = 1 if x > y (unsigned)
    sub  $v0, $t1, $t0      # 1 if x>y, -1 if x<y, 0 if equal
    jr   $ra
    nop