probe:
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    move    $s0, $a0
    sra     $t0, $s0, 31
    xor     $s0, $s0, $t0
    subu    $s0, $s0, $t0
    li      $s1, 1
    li      $t0, 10
    bge     $s0, $t0, p_loop
    move    $v0, $s1
    j       p_done
    nop
p_loop:
    addiu   $s1, $s1, 1
    div     $s0, $t0
    mflo    $s0
    bge     $s0, $t0, p_loop
    nop
p_done:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop