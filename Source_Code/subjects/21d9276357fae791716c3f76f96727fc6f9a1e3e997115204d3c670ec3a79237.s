probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    slti    $t0, $a1, 2
    bne     $t0, $zero, .p_zero
    nop
    li      $v0, 0
    li      $t0, 0
    li      $t1, 1
.p_loop:
    sll     $t2, $t0, 2
    add     $t3, $a0, $t2
    lw      $t4, 0($t3)
    sll     $t5, $t1, 2
    add     $t6, $a0, $t5
    lw      $t7, 0($t6)
    beq     $t4, $zero, .p_next
    nop
    beq     $t7, $zero, .p_next
    nop
    slt     $t8, $t4, $zero
    slt     $t9, $t7, $zero
    bne     $t8, $t9, .p_count
    nop
.p_next:
    addiu   $t1, $t1, 1
    addiu   $t0, $t0, 1
    blt     $t1, $a1, .p_loop
    nop
    j       .p_done
    nop
.p_count:
    addiu   $v0, $v0, 1
    j       .p_next
    nop
.p_zero:
    li      $v0, 0
.p_done:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop