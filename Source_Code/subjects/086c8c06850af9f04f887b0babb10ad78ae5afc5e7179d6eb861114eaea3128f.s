probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    sw      $s4, 0($sp)

    move    $s0, $a0
    move    $s1, $a1
    li      $s2, 0
    li      $s3, 0

p_loop:
    beq     $s1, $zero, p_done
    nop

    lw      $a0, 0($s0)
    jal     magnitude
    nop

    add     $s4, $v0, $s3
    sltu    $s3, $s4, $v0
    addu    $s3, $s4, $s3

    addiu   $s0, $s0, 4
    addiu   $s1, $s1, -1
    j       p_loop
    nop

p_done:
    move    $v0, $s3

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    lw      $s4, 0($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop