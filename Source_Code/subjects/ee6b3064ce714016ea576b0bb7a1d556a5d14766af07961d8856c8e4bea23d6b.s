probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    slti    $t0, $a1, 2
    bne     $t0, $zero, p_ret_zero
     nop
    li      $v0, -2147483648
    li      $t0, 0
p_outer:
    sll     $t1, $t0, 2
    add     $t2, $a0, $t1
    lw      $t3, 0($t2)
    addiu   $t4, $t0, 1
p_inner:
    sll     $t5, $t4, 2
    add     $t6, $a0, $t5
    lw      $t7, 0($t6)
    sub     $t8, $t3, $t7
    slt     $t9, $v0, $t8
    beq     $t9, $zero, p_no_upd
     nop
    move    $v0, $t8
p_no_upd:
    addiu   $t4, $t4, 1
    blt     $t4, $a1, p_inner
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