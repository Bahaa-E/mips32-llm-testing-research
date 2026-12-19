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

    beq     $s1, $zero, p_.done
    nop

p_.loop:
    lw      $a0, 0($s0)
    jal     magnitude
    nop

    add     $s2, $s2, $v0
    addiu   $s0, $s0, 4
    addiu   $s1, $s1, -1
    bne     $s1, $zero, p_.loop
    nop

p_.done:
    move    $v0, $s2

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop