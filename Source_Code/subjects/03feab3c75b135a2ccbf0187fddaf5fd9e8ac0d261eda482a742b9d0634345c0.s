probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_probe_body
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_probe_body:
    li      $t0, 31
    subu    $t0, $t0, $a1       # t0 = 31 - k
    sllv    $t1, $a0, $a1       # t1 = x << k
    srlv    $t1, $t1, $t0       # t1 = (x << k) >> (31-k)
    sllv    $t2, $a0, $t0       # t2 = x << (31-k)
    srlv    $t2, $t2, $t0       # t2 = (x << (31-k)) >> (31-k)
    or      $v0, $t1, $t2       # v0 = high_bits | low_bits
    jr      $ra
    nop