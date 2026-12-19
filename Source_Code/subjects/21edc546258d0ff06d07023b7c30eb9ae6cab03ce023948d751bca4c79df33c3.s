probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $a2, 0($sp)
    move    $v0, $a0
    slt     $t0, $a0, $a1
    beq     $t0, $zero, p_hi
    nop
    move    $v0, $a1
    j       p_ret
    nop
p_hi:
    slt     $t0, $a0, $a2
    beq     $t0, $zero, p_ret
    nop
    move    $v0, $a2
p_ret:
    lw      $a2, 0($sp)
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop