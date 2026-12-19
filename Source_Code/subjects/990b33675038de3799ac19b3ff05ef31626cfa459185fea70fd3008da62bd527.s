probe:
    # Step 1: pairwise bit sums into 2-bit fields
    li   $t0, 0x55555555
    srl  $t1, $a0, 1
    and  $t1, $t1, $t0
    sub  $a0, $a0, $t1

    # Step 2: 2-bit field sums into 4-bit fields
    li   $t0, 0x33333333
    and  $t2, $a0, $t0
    srl  $t1, $a0, 2
    and  $t1, $t1, $t0
    add  $a0, $t2, $t1

    # Step 3: 4-bit field sums into 8-bit fields
    li   $t0, 0x0F0F0F0F
    srl  $t1, $a0, 4
    add  $a0, $a0, $t1
    and  $a0, $a0, $t0

    # Step 4/5: fold the four byte counts into the low byte
    srl  $t1, $a0, 8
    add  $a0, $a0, $t1
    srl  $t1, $a0, 16
    add  $a0, $a0, $t1

    andi $v0, $a0, 0xFF
    jr   $ra
    nop