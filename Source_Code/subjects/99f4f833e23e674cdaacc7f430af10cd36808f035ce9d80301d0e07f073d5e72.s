probe:
    sltu $t0,$a1,$a0
    sltu $t1,$a0,$a1
    subu $v0,$t0,$t1
    jr $ra
    nop