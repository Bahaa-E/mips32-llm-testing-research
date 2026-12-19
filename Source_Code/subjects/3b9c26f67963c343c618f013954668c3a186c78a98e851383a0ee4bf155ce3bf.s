probe:
    xor $t0, $a0, $a1
    and $t1, $a0, $a1
    sra $t0, $t0, 1
    addu $v0, $t1, $t0
    jr $ra
    nop