probe:
    sltu $t0, $a0, $a1
    sltu $t1, $a1, $a0
    add  $v0, $t0, $t1
    jr   $ra
    nop