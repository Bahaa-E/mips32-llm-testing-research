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
    li      $t2, 1
    addiu   $t3, $a0, 4
    move    $t4, $t3

p_outer:
    lw      $t5, 0($t4)
    li      $t6, 1

p_inner:
    add     $t7, $t6, $t6
    sll     $t7, $t7, 2
    add     $t8, $t4, $t7
    lw      $t9, 0($t8)
    bne     $t5, $t9, p_inner_done
    nop

    addiu   $t6, $t6, 1
    j       p_inner
    nop

p_inner_done:
    slt     $s1, $t6, $t2
    ble     $s1, $zero, p_update
    nop

p_outer_next:
    addiu   $t4, $t4, 4
    addiu   $t3, $t3, 4
    slt     $s2, $t3, $a0
    add     $s3, $a0, $a1
    sll     $s3, $s3, 2
    bge     $t4, $s3, p_ret
    nop

    j       p_outer
    nop

p_update:
    move    $t2, $t6

    j       p_outer_next
    nop