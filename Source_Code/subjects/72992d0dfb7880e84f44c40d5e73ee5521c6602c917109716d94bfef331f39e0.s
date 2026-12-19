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
    li      $t0, 0

p_loop:
    slti    $t1, $t0, 16
    beq     $t1, $zero, p_done
    nop

    lw      $t2, 0($s0)
    add     $s3, $s3, $t2
    slt     $t3, $zero, $s3
    move    $s3, $t3
    add     $s2, $s2, $s3

    addiu   $s0, $s0, 4
    addiu   $t0, $t0, 1
    j       p_loop
    nop

p_done:
    move    $v0, $s2

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop