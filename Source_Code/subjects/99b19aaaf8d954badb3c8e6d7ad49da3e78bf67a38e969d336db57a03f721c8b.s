probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    li      $s0, 0
    li      $s1, 0
    li      $s2, 32
    li      $s3, 1
p_loop:
    beq     $s1, $s2, p_done
    nop
    sllv    $s3, $s3, $s1
    and     $t0, $a0, $s3
    beq     $t0, $zero, p_skip
    nop
    li      $t1, 1
    sllv    $t1, $t1, $s1
    or      $s0, $s0, $t1
p_skip:
    addiu   $s1, $s1, 1
    j       p_loop
    nop
p_done:
    move    $v0, $s0
    lw      $ra, 12($sp)
    lw      $s0, 8($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop