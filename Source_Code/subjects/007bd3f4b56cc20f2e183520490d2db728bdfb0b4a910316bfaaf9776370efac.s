probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    move    $s0, $a0
    li      $s1, 0
    li      $t0, 32
p_loop:
    andi    $t1, $s0, 1
    add     $s1, $s1, $t1
    srli    $s0, $s0, 1
    addiu   $t0, $t0, -1
    bne     $t0, $zero, p_loop
    nop
    move    $v0, $s1
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop