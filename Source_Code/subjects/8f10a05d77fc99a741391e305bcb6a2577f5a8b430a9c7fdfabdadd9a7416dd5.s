probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)

    li      $v0, 0
    li      $t0, 1

    slt     $t1, $a1, $t0
    beq     $t1, $zero, p_scan
    nop

p_ret:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_scan:
    addiu   $t2, $zero, 1
    move    $t3, $a0
    lw      $t4, 0($t3)
    move    $t5, $t4

p_inner:
    addiu   $t6, $t2, 1
    sll     $t7, $t6, 2
    add     $t7, $t7, $a0
    lw      $s0, 0($t7)
    bne     $s0, $t5, p_reset
    nop

    addiu   $t2, $t2, 1
    move    $t3, $t7
    j       p_inner_chk
    nop

p_reset:
    move    $t2, $t6
    move    $t3, $t7
    move    $t5, $s0

p_inner_chk:
    slt     $t1, $t2, $a1
    bne     $t1, $zero, p_inner
    nop

    slt     $t1, $t2, $v0
    blez    $t1, p_ret
    nop

    move    $v0, $t2
    j       p_ret
    nop