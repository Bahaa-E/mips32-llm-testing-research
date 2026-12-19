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
    li      $s3, 1
    li      $s4, 0
p_loop:
    beq     $s3, $s1, p_done
    nop
    sll     $t0, $s3, 2
    add     $t0, $s0, $t0
    lw      $a0, 0($t0)
    move    $a1, $s3
    jal     lowmul
    nop
    add     $s4, $s4, $v0
    addiu   $s3, $s3, 1
    j       p_loop
    nop
p_done:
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