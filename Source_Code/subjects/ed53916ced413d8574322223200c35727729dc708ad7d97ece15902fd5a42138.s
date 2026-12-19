probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    slti    $t0, $a1, 2
    bne     $t0, $zero, .p_zero
     nop
    move    $s0, $a0
    move    $s1, $a1
    lw      $s2, 0($s0)
    li      $s3, 0
    addiu   $t0, $zero, 1
    move    $t1, $t0
.p_outer:
    sll     $t2, $t1, 2
    add     $t3, $s0, $t2
    lw      $t4, 0($t3)
    addiu   $t5, $t1, 1
.p_inner:
    sll     $t6, $t5, 2
    add     $t7, $s0, $t6
    lw      $t8, 0($t7)
    sub     $t9, $t8, $t4
    slt     $ra, $s3, $t9
    beq     $ra, $zero, .p_skip
     nop
    move    $s3, $t9
.p_skip:
    addiu   $t5, $t5, 1
    blt     $t5, $s1, .p_inner
     nop
    addiu   $t1, $t1, 1
    blt     $t1, $s1, .p_outer
     nop
    move    $v0, $s3
    j       .p_ret
     nop
.p_zero:
    li      $v0, 0
.p_ret:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
     nop