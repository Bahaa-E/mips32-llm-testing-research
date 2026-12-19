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

p_loop:
    beq     $s3, $s1, p_done
    nop

    sll     $t0, $s3, 2
    add     $t0, $t0, $s0
    lw      $a0, 0($t0)
    jal     p_magnitude
    nop

    add     $s2, $s2, $v0
    nop

    addiu   $s3, $s3, 1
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

p_magnitude:
    sra     $t0, $a0, 31
    xor     $v0, $a0, $t0
    sub     $v0, $v0, $t0
    jr      $ra
    nop