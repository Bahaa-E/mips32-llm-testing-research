probe:
    sltu $t0, $a0, $a1
    sltu $t1, $a1, $a0
    move $v0, $t0
    sub  $v0, $v0, $t1
    jr   $ra
    nop