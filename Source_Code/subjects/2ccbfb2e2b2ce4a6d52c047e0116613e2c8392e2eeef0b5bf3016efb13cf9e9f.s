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
    sllv    $v0, $a0, $a1       # v0 = x << k
    srav    $t1, $a0, $t0       # t1 = x >> (31 - k)  (arithmetic)
    and     $t1, $t1, $a1       # t1 = (x >> (31-k)) & k
    or      $v0, $v0, $t1       # v0 = (x << k) | ((x >> (31-k)) & k)
    jr      $ra
    nop