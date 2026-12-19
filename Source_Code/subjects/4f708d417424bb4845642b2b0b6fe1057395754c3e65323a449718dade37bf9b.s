probe:
    addu $v0, $a0, $a1
    xor $t0, $a0, $v0
    xor $t1, $a1, $v0
    and $t0, $t0, $t1
    bgez $t0, p_done
    nop
    sra $t1, $a0, 31
    lui $v0, 0x7fff
    ori $v0, $v0, 0xffff
    xor $v0, $v0, $t1
p_done:
    jr $ra
    nop