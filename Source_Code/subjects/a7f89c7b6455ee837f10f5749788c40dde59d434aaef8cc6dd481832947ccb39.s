probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_main
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_main:
    li      $v0, 0
    slti    $t0, $a1, 2
    bne     $t0, $zero, p_ret
    nop
    li      $t1, 0
    subu    $t2, $a1, 1

p_loop:
    sll     $t3, $t1, 2
    add     $t4, $a0, $t3
    lw      $t5, 0($t4)
    lw      $t6, 4($t4)
    slt     $t7, $t5, $t6
    add     $v0, $v0, $t7
    addiu   $t1, $t1, 1
    blt     $t1, $t2, p_loop
    nop

p_ret:
    jr      $ra
    nop