probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)

    move    $s0, $a0
    move    $s1, $a1
    li      $s2, 0
    li      $s3, 0

    blez    $s1, p_probe_done
     nop

    li      $s2, 1
    addiu   $s3, $s0, 4
    addiu   $t0, $s1, -1
    li      $t1, 1

p_probe_loop:
    bge     $t1, $t0, p_probe_update
     nop

    lw      $t2, 0($s3)
    lw      $t3, 4($s3)
    bne     $t2, $t3, p_probe_update
     nop

    addiu   $s2, $s2, 1

p_probe_update:
    addiu   $s3, $s3, 4
    addiu   $t1, $t1, 1
    blt     $t1, $t0, p_probe_loop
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