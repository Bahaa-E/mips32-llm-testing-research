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
    andi    $t0, $a1, 31
    beq     $t0, $zero, p_ret
    nop
    sllv    $t1, $a0, $t0
    subu    $t2, 32, $t0
    srlv    $t3, $a0, $t2
    or      $v0, $t1, $t3
    jr      $ra
    nop

p_ret:
    move    $v0, $a0
    jr      $ra
    nop