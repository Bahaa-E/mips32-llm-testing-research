probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    move    $s0, $a0
    sra     $s1, $s0, 31
    xor     $s0, $s0, $s1
    sub     $s0, $s0, $s1
    li      $s2, 1
    li      $s3, 10
    bge     $s0, 10, p_probe_loop
    nop
p_probe_done:
    move    $v0, $s2
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop
p_probe_loop:
    addiu   $s2, $s2, 1
    div     $s0, $s3
    mflo    $s0
    bge     $s0, 10, p_probe_loop
    nop
    j       p_probe_done
    nop