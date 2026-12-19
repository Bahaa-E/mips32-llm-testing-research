probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $a2, 0($sp)

    # Clamp x ($a0) to [lo ($a1), hi ($a2)]
    # if x < lo, result = lo
    slt     $t0, $a0, $a1
    beq     $t0, $zero, p_after_lo
    nop
    move    $a0, $a1
    j       p_after_clamp
    nop

p_after_lo:
    # if x > hi, result = hi
    lw      $t1, 0($sp)
    slt     $t0, $t1, $a0
    beq     $t0, $zero, p_after_clamp
    nop
    move    $a0, $t1

p_after_clamp:
    move    $v0, $a0

    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop