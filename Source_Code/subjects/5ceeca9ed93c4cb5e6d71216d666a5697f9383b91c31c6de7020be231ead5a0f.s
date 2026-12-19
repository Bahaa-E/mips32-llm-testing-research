probe:
    sllv $t0,$a0,$a1
    subu $t1,$zero,$a1
    srlv $t2,$a0,$t1
    or $v0,$t0,$t2
    jr $ra
    nop