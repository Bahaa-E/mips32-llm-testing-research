probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_floor_half
    nop
    move    $v0, $a0
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop

p_floor_half:
    add     $t0, $a0, $a1
    sra     $t0, $t0, 1
    sll     $t1, $t0, 1
    sub     $t1, $t0, $t1
    bgez    $t1, p_fh_ret
    nop
    addi    $t0, $t0, -1
p_fh_ret:
    move    $a0, $t0
    jr      $ra
    nop