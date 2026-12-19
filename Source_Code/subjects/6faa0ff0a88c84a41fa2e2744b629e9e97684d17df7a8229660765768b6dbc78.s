probe:
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    move    $s0, $a0
    bgez    $s0, p_pos
    nop
    subu    $s0, $zero, $s0
p_pos:
    li      $s1, 1
    li      $s2, 10
    li      $s3, 0
p_loop:
    slti    $t0, $s0, 10
    bne     $t0, $zero, p_done
    nop
    div     $s0, $s2
    mflo    $s0
    addiu   $s1, $s1, 1
    j       p_loop
    nop
p_done:
    move    $v0, $s1
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop