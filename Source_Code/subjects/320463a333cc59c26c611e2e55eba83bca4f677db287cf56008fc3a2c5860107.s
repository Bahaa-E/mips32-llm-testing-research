probe:
    subu    $sp, $sp, 8
    sw      $ra, 4($sp)
    sw      $a1, 0($sp)
    jal     p_rot
    nop
    lw      $a1, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop

p_rot:
    li      $t0, 32
    subu    $t0, $t0, $a1
    sllv    $v0, $a0, $a1
    srlv    $t1, $a0, $t0
    or      $v0, $v0, $t1
    jr      $ra
    nop