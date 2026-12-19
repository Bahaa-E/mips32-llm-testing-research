probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    sw      $s1, 4($sp)
    sw      $s2, 0($sp)

    move    $s0, $a0
    sra     $s1, $a0, 31
    xor     $s0, $s0, $s1
    subu    $s0, $s0, $s1

    li      $s1, 0
    li      $s2, 1

p_loop:
    beq     $s0, $zero, p_done
    nop

    li      $t0, 10
    div     $s0, $t0
    mflo    $s0
    mfhi    $t1

    add     $s1, $s1, $t1
    mul     $s2, $s2, -1

    j       p_loop
    nop

p_done:
    mul     $v0, $s1, $s2

    lw      $s2, 0($sp)
    lw      $s1, 4($sp)
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addu    $sp, $sp, 16
    jr      $ra
    nop