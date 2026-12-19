probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    beq     $a2, $zero, p_eq
    nop
    li      $t0, 0
p_loop:
    sll     $t1, $t0, 2
    add     $t2, $a0, $t1
    add     $t3, $a1, $t1
    lw      $t4, 0($t2)
    lw      $t5, 0($t3)
    slt     $t6, $t4, $t5
    beq     $t6, $zero, p_check_gt
    nop
    li      $v0, -1
    j       p_ret
    nop
p_check_gt:
    slt     $t6, $t5, $t4
    beq     $t6, $zero, p_next
    nop
    li      $v0, 1
    j       p_ret
    nop
p_next:
    addiu   $t0, $t0, 1
    blt     $t0, $a2, p_loop
    nop
p_eq:
    li      $v0, 0
p_ret:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop