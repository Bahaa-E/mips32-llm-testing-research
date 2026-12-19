probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_floor_half
    nop
    move    $v0, $v1
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop

p_floor_half:
    add     $t0, $a0, $a1
    sra     $t1, $t0, 31
    srl     $t2, $t0, 1
    sub     $v1, $t2, $t1
    jr      $ra
    nop