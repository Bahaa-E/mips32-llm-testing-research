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

p_probe_outer:
    move    $t0, $s3
    lw      $t1, 0($t0)
    li      $t2, 1
    add     $t3, $t0, $t2
    li      $t4, 1
    mul     $t4, $t4, $s1
    sll     $t4, $t4, 2
    add     $t3, $t3, $t4
    sub     $t3, $t3, $s0
    srli    $t3, $t3, 2
    addiu   $t3, $t3, -1
    beq     $t3, $zero, p_probe_done
     nop

p_probe_inner:
    lw      $t5, 0($t0)
    lw      $t6, 4($t0)
    bne     $t5, $t6, p_probe_advance
     nop
    addiu   $s2, $s2, 1
    addiu   $t0, $t0, 4
    j       p_probe_inner
     nop

p_probe_advance:
    addiu   $s3, $s3, 4

p_probe_done:
    sll     $v0, $s2, 0

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
     nop