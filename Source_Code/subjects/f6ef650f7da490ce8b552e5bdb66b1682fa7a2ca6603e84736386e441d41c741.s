probe:
    addu $v0, $a0, $a1
    xor $t0, $a0, $v0
    xor $t1, $a1, $v0
    and $t0, $t0, $t1
    bgez $t0, p_done
    nop
    lui $t2, 0x8000
    sra $t3, $a0, 31
    nor $t3, $t3, $zero
    xor $v0, $t2, $t3
p_done:
    jr $ra
    nop