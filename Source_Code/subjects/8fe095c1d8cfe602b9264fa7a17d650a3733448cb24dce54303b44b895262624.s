probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    li      $s0, 0
    li      $s1, 32
    li      $s2, 1
p_loop:
    andi    $t0, $a0, 1
    sllv    $t1, $s2, $s0
    or      $s0, $s0, $t1
    srli    $a0, $a0, 1
    addiu   $s1, $s1, -1
    bne     $s1, $zero, p_loop
    nop
    move    $v0, $s0
    lw      $ra, 12($sp)
    lw      $s0, 8($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop