probe:
    li      $v0, 0
    blez    $a1, p_ret
    li      $t0, 1
    move    $t1, $t0
    addi    $t2, $a0, 4
    add     $t3, $a0, 4
p_loop:
    beq     $t0, $a1, p_check
    lw      $t4, 0($t2)
    lw      $t5, 0($t3)
    slt     $t6, $t5, $t4
    bne     $t6, $zero, p_check
    addi    $t1, $t1, 1
    addi    $t2, $t2, 4
    addi    $t3, $t3, 4
    addi    $t0, $t0, 1
    j       p_loop
    nop
p_check:
    slt     $t7, $t1, $v0
    beq     $t7, $zero, p_done
    move    $v0, $t1
p_done:
    addi    $t0, $t0, 1
    blez    $t7, p_ret
    j       p_loop
    nop
p_ret:
    jr      $ra
    nop