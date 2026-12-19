probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $fp, 0($sp)

    beq     $a1, $zero, p_zero
    nop

    sllv    $t0, $a0, $a1
    nop
    li      $t1, 32
    sub     $t2, $t1, $a1
    srlv    $t3, $a0, $t2
    nop
    or      $v0, $t0, $t3
    nop
    j       p_done
    nop

p_zero:
    move    $v0, $a0
    nop

p_done:
    lw      $fp, 0($sp)
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop