probe:
    subu  $sp, $sp, 8
    sw    $ra, 4($sp)
    jal   p_med
    nop
    lw    $ra, 4($sp)
    addu  $sp, $sp, 8
    jr    $ra
    nop

p_med:
    # $a0, $a1, $a2 hold the three words
    move  $t0, $a0
    move  $t1, $a1
    move  $t2, $a2

    # Sort so that $t0 <= $t1 <= $t2
    # Pair (a0, a1)
    ble   $t0, $t1, p_skip01
    nop
    move  $t3, $t0
    move  $t0, $t1
    move  $t1, $t3
p_skip01:
    # Pair (t0, t2)
    ble   $t0, $t2, p_skip02
    nop
    move  $t3, $t0
    move  $t0, $t2
    move  $t2, $t3
p_skip02:
    # Pair (t1, t2)
    ble   $t1, $t2, p_skip12
    nop
    move  $t3, $t1
    move  $t1, $t2
    move  $t2, $t3
p_skip12:

    # Median is now in $t1
    move  $v0, $t1
    jr    $ra
    nop