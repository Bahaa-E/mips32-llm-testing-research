probe:
    addiu $sp, $sp, -24
    sw    $ra, 20($sp)
    sw    $s0, 16($sp)
    sw    $s1, 12($sp)
    sw    $s2, 8($sp)
    sw    $s3, 4($sp)
    move  $s0, $a0
    move  $s1, $a1
    li    $s2, 0
    blez  $s1, p_done
    li    $s3, 0
    addiu $s3, $s3, 1
    beq   $s3, $s1, p_done
    nop
p_outer:
    sll   $t0, $s3, 2
    add   $t1, $s0, $t0
    lw    $t2, 0($t1)
    li    $t3, 0
p_inner:
    sll   $t4, $t3, 2
    add   $t5, $s0, $t4
    lw    $t6, 0($t5)
    sub   $t7, $t2, $t6
    blez  $t7, p_skip
    nop
    ble   $t7, $s2, p_skip
    nop
    move  $s2, $t7
p_skip:
    addiu $t3, $t3, 1
    blt   $t3, $s3, p_inner
    nop
    addiu $s3, $s3, 1
    blt   $s3, $s1, p_outer
    nop
p_done:
    move  $v0, $s2
    lw    $ra, 20($sp)
    lw    $s0, 16($sp)
    lw    $s1, 12($sp)
    lw    $s2, 8($sp)
    lw    $s3, 4($sp)
    addiu $sp, $sp, 24
    jr    $ra
    nop