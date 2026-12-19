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
    move    $s2, $zero
    beq     $s1, $zero, p_.ret
    nop
    li      $s3, 1
    li      $s4, 0
p_.loop:
    sll     $t0, $s2, 2
    add     $a0, $s0, $t0
    lw      $a0, 0($a0)
    move    $a1, $s3
    jal     lowmul
    nop
    add     $s4, $s4, $v0
    addiu   $s3, $s3, 1
    addiu   $s2, $s2, 1
    blt     $s2, $s1, p_.loop
    nop
p_.ret:
    move    $v0, $s4
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    lw      $s4, 0($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop