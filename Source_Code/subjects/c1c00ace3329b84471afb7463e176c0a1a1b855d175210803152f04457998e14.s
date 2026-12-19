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
    nop
    li    $s3, 0
    subu  $t0, $s1, 1
    li    $t1, 4
    mul   $t0, $t0, $t1
    addu  $t0, $t0, $s0
p_outer:
    lw    $t2, 0($s0)
    addu  $t3, $s0, $t1
p_inner:
    lw    $t4, 0($t3)
    sub   $t5, $t2, $t4
    blez  $t5, p_skip
    nop
    slt   $t6, $s2, $t5
    beq   $t6, $zero, p_skip
    nop
    move  $s2, $t5
p_skip:
    addiu $t3, $t3, 4
    bne   $t3, $t0, p_inner
    nop
    addiu $s0, $s0, 4
    bne   $s0, $t0, p_outer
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