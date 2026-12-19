probe:
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    li      $s0, 1
    bltz    $a0, p_neg
    nop
    b       p_count
    nop
p_neg:
    neg     $a0, $a0
    nop
p_count:
    li      $t0, 10
    div     $a0, $t0
    mflo    $a0
    addiu   $s0, $s0, 1
    bnez    $a0, p_count
    nop
p_done:
    move    $v0, $s0
    lw      $s0, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop