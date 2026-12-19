probe:
    addu $v0, $a0, $a1
    xor $t0, $a0, $v0
    xor $t1, $a1, $v0
    and $t0, $t0, $t1
    bgez $t0, p_done
    nop
    lui $t2, 0x8000
    srl $t3, $a0, 31
    addiu $t2, $t2, -1
    addu $v0, $t2, $t3
p_done:
    jr $ra
    nop