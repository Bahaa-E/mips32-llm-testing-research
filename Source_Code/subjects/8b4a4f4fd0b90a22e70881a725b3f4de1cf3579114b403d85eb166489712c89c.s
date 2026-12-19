probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    slti    $t0, $a1, 2
    bne     $t0, $zero, p_ret0
     nop
    li      $v0, 0
    li      $t1, 1
p_loop:
    lw      $t2, 0($a0)
    lw      $t3, 4($a0)
    slt     $t4, $t2, $t3
    add     $v0, $v0, $t4
    addiu   $a0, $a0, 4
    addiu   $t1, $t1, 1
    blt     $t1, $a1, p_loop
     nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
     nop
p_ret0:
    li      $v0, 0
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
     nop