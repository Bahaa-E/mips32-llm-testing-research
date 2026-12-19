probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $a2, 0($sp)
    move    $v0, $a0
    slt     $t0, $v0, $a1
    beq     $t0, $zero, p_skip_lo
    nop
    move    $v0, $a1
    nop
p_skip_lo:
    lw      $t1, 0($sp)
    slt     $t2, $t1, $v0
    beq     $t2, $zero, p_skip_hi
    nop
    move    $v0, $t1
    nop
p_skip_hi:
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop