probe:
    sltu $t0, $a0, $a1
    sltu $t1, $a1, $a0
    subu $v0, $t1, $t0
    jr $ra
    nop