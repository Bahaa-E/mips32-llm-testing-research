probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)

    li      $v0, 0
    li      $t0, 1

    slt     $t1, $a1, $t0
    bne     $t1, $zero, p_done
     nop

    move    $t2, $a0
    lw      $t3, 0($t2)
    li      $t4, 1

p_outer:
    move    $t5, $t4
    li      $t6, 1
    sll     $t7, $t6, 2
    add     $t5, $t5, $t7
    sub     $t5, $a1, $t5
    slt     $t8, $t5, $zero
    bne     $t8, $zero, p_done
     nop

    move    $t9, $t4
    addiu   $t9, $t9, -1
    sll     $t9, $t9, 2
    add     $t9, $a0, $t9
    lw      $t9, 0($t9)
    beq     $t9, $t3, p_advance
     nop

    move    $t5, $t4
    addiu   $t5, $t5, -1
    slt     $t8, $v0, $t5
    beq     $t8, $zero, p_store
     nop
    move    $v0, $t5

p_store:
    move    $t4, $t4
    addiu   $t4, $t4, 1
    j       p_outer
     nop

p_advance:
    addiu   $t4, $t4, 1
    lw      $t3, 0($t2)
    j       p_outer
     nop

p_done:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
     nop