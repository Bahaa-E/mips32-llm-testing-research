probe:
    subu $t0, $zero, $a1
    sllv $t1, $a0, $a1
    srlv $t2, $a0, $t0
    or $v0, $t1, $t2
    jr $ra
    nop