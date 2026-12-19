probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    slti    $t0, $a1, 2
    bne     $t0, $zero, p_ret_zero
     nop
    li      $v0, 0
    li      $t1, 0
p_outer:
    li      $t2, 1
    sll     $t3, $t1, 2
    add     $t4, $a0, $t3
    lw      $t5, 0($t4)
p_inner:
    sll     $t6, $t2, 2
    add     $t7, $a0, $t6
    lw      $t8, 0($t7)
    sub     $t9, $t8, $t5
    blez    $t9, p_skip
     nop
    slt     $s0, $v0, $t9
    beq     $s0, $zero, p_skip
     nop
    move    $v0, $t9
p_skip:
    addiu   $t2, $t2, 1
    blt     $t2, $a1, p_inner
     nop
    addiu   $t1, $t1, 1
    blt     $t1, $a1, p_outer
     nop
p_ret_zero:
    move    $v0, $zero
p_ret:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
     nop