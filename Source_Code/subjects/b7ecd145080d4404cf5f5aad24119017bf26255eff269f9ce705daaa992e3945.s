probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    slti    $t0, $a1, 2
    bne     $t0, $zero, p_ret_zero
     nop
    li      $v0, 0
    li      $t0, 0
p_outer:
    li      $t1, 0
p_inner:
    sll     $t2, $t0, 2
    add     $t3, $a0, $t2
    lw      $t4, 0($t3)
    sll     $t5, $t1, 2
    add     $t6, $a0, $t5
    lw      $t7, 0($t6)
    sub     $t8, $t4, $t7
    ble     $t8, $v0, p_skip
     nop
    move    $v0, $t8
p_skip:
    addiu   $t1, $t1, 1
    blt     $t1, $t0, p_inner
     nop
    addiu   $t0, $t0, 1
    blt     $t0, $a1, p_outer
     nop
    j       p_ret
     nop
p_ret_zero:
    li      $v0, 0
p_ret:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
     nop