probe:
    and $t0, $a0, $a1
    xor $t1, $a0, $a1
    sra $t1, $t1, 1
    addu $v0, $t0, $t1
    jr $ra
    nop