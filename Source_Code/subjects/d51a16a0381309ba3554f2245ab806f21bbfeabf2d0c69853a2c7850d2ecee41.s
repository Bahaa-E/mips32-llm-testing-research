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
    addiu   $sp, $sp, -40
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $ra, 32($sp)
    slti    $s0, $a1, 2
    beq     $s0, $zero, p_init
    nop
p_zero:
    li      $v0, 0
    j       p_ret
    nop
p_init:
    li      $s1, 1
    li      $s2, 0
    sll     $s3, $s1, 2
    add     $s4, $a0, $s3
    lw      $s5, 0($s4)
    lw      $s6, 0($a0)
    j       p_outer_test
    nop

p_outer:
    add     $s4, $a0, $s3
    lw      $s5, 0($s4)
    li      $s2, 0

p_inner_test:
    sll     $t0, $s2, 2
    add     $t1, $a0, $t0
    lw      $t2, 0($t1)
    sub     $t3, $s5, $t2
    blez    $t3, p_inner_skip
    nop
    ble     $t3, $s6, p_inner_skip
    nop
    move    $s6, $t3
p_inner_skip:
    addiu   $s2, $s2, 1
    bge     $s2, $s1, p_inner_test
    nop
    addiu   $s1, $s1, 1
    addiu   $s3, $s3, 4
    bge     $s1, $a1, p_outer_test
    nop
    j       p_outer
    nop

p_outer_test:
    blt     $s1, $a1, p_outer
    nop
    move    $v0, $s6

p_ret:
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $ra, 32($sp)
    addiu   $sp, $sp, 40
    jr      $ra
    nop