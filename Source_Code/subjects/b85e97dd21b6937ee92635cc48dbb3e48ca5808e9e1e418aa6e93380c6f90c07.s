probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    li      $s0, 0
    li      $s1, 0
    li      $s2, 0
    li      $s3, 0
    blez    $a1, p_done
    nop
    move    $s2, $a0
    li      $s3, 0
p_loop:
    lw      $t0, 0($s2)
    addiu   $s1, $s1, $t0
    blez    $s1, p_skip
    nop
    slt     $t1, $s0, $s1
    add     $s0, $t1, $s0
p_skip:
    addiu   $s2, $s2, 4
    addiu   $s3, $s3, 1
    bne     $s3, $a1, p_loop
    nop
p_done:
    move    $v0, $s0
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop