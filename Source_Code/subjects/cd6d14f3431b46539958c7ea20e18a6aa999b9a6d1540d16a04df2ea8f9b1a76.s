probe:
    addu $v0, $a0, $a1
    xor $t0, $a0, $v0
    xor $t1, $a1, $v0
    and $t0, $t0, $t1
    bgez $t0, p_done
    nop
    lui $v0, 0x8000
    bltz $a0, p_done
    nop
    addiu $v0, $v0, -1
p_done:
    jr $ra
    nop