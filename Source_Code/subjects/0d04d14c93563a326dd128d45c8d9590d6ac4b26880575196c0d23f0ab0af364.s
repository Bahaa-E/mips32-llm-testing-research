probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    sw      $s1, 4($sp)
    sw      $s2, 0($sp)

    move    $s0, $a0
    li      $s1, 32
    li      $s2, 0

p_loop:
    beq     $s1, $zero, p_done
    nop

    sll     $s2, $s2, 1
    andi    $t0, $s0, 1
    or      $s2, $s2, $t0
    srl     $s0, $s0, 1
    addi    $s1, $s1, -1
    j       p_loop
    nop

p_done:
    move    $v0, $s2

    lw      $ra, 12($sp)
    lw      $s0, 8($sp)
    lw      $s1, 4($sp)
    lw      $s2, 0($sp)
    addu    $sp, $sp, 16
    jr      $ra
    nop