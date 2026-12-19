probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_floor_div2
    nop
    move    $v0, $v1
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop

p_floor_div2:
    add     $t0, $a0, $a1
    sra     $v1, $t0, 1
    andi    $t1, $t0, 1
    sub     $v1, $v1, $t1
    jr      $ra
    nop