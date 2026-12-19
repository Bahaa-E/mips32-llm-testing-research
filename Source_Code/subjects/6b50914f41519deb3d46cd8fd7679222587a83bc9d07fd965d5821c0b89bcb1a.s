probe:
    subu    $sp, $sp, 8
    sw      $ra, 4($sp)
    sw      $s0, 0($sp)
    move    $s0, $a0
    li      $t0, 31
    and     $t1, $a1, $t0
    sllv    $t2, $s0, $t1
    srav    $v0, $s0, $t1
    or      $v0, $v0, $t2
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop