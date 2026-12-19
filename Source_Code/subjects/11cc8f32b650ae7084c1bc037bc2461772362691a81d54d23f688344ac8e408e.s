probe:
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    move    $s0, $a0
    move    $s1, $a1
    li      $s2, 0
    li      $s3, 0
    li      $s4, 1
p_loop:
    beq     $s4, $s1, p_done
    nop
    sll     $t0, $s4, 2
    addu    $t0, $s0, $t0
    lw      $a0, 0($t0)
    move    $a1, $s4
    jal     lowmul
    nop
    addu    $s3, $s3, $v0
    addiu   $s4, $s4, 1
    j       p_loop
    nop
p_done:
    move    $v0, $s3
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop