probe:
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    li      $s0, 10
    move    $s1, $a0
    bgez    $s1, p_pos
    nop
    neg     $s1, $s1
p_pos:
    li      $v0, 1
    div     $s1, $s0
    mflo    $s1
    mfhi    $t0
    beqz    $s1, p_done
    nop
    addiu   $v0, $v0, 1
    j       p_pos
    nop
p_done:
    lw      $s1, 12($sp)
    lw      $s0, 16($sp)
    lw      $ra, 20($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop