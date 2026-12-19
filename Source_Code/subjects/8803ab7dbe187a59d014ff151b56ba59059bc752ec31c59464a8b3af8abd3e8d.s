probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    move    $s0, $a0
    move    $s1, $a1
    li      $s2, 0
    blez    $s1, p_ret
    nop
    li      $s3, 0
    li      $s4, 0
    li      $s5, 0
    li      $s6, 0
p_loop:
    lw      $t0, 0($s0)
    add     $t1, $s3, $t0
    blez    $t1, p_skip
    nop
    move    $s3, $t1
    b       p_upd
    nop
p_skip:
    li      $s3, 0
p_upd:
    blez    $s3, p_noupd
    nop
    ble     $s3, $s4, p_noupd
    nop
    move    $s4, $s3
p_noupd:
    add     $s5, $s5, $t0
    blez    $s5, p_skip2
    nop
    ble     $s5, $s6, p_skip2
    nop
    move    $s6, $s5
p_skip2:
    addiu   $s0, $s0, 4
    addiu   $s1, $s1, -1
    bnez    $s1, p_loop
    nop
p_ret:
    move    $v0, $s4
    blez    $s6, p_ret2
    nop
    ble     $s6, $v0, p_ret2
    nop
    move    $v0, $s6
p_ret2:
    lw      $ra, 20($sp)
    jr      $ra
    addiu   $sp, $sp, 24
    nop