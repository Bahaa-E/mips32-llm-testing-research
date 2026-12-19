probe:
    # Build SWAR constants without static data.
    lui   $t0, 0x5555
    ori   $t0, $t0, 0x5555        # $t0 = 0x55555555
    lui   $t1, 0x3333
    ori   $t1, $t1, 0x3333        # $t1 = 0x33333333
    lui   $t2, 0x0F0F
    ori   $t2, $t2, 0x0F0F        # $t2 = 0x0F0F0F0F

    # Pairwise 2-bit field sums: x -= (x >> 1) & 0x55555555
    srl   $t3, $a0, 1
    and   $t3, $t3, $t0
    sub   $t3, $a0, $t3

    # 4-bit field sums: (x & 0x33..) + ((x >> 2) & 0x33..)
    srl   $t4, $t3, 2
    and   $t4, $t4, $t1
    and   $t5, $t3, $t1
    add   $t3, $t4, $t5

    # 8-bit field sums: (x + (x >> 4)) & 0x0F0F0F0F
    srl   $t4, $t3, 4
    add   $t3, $t3, $t4
    and   $t3, $t3, $t2

    # Fold bytes: x += x >> 8; x += x >> 16
    srl   $t4, $t3, 8
    add   $t3, $t3, $t4
    srl   $t4, $t3, 16
    add   $t3, $t3, $t4

    # Low byte holds the count (0..32).
    ori   $t4, $zero, 0xFF
    and   $v0, $t3, $t4

    jr    $ra
    nop                           # delay slot; stack and $s/$fp/$gp untouched