probe:
    li      $v0, 0
    ble     $a1, $zero, p_ret
    nop
    li      $t0, 1
    move    $t1, $t0
    move    $t2, $t0
    addi    $t3, $zero, 1
p_loop:
    beq     $t3, $a1, p_cmp
    nop
    sll     $t4, $t3, 2
    add     $t5, $a0, $t4
    lw      $t6, 0($t5)
    lw      $t7, -4($t5)
    ble     $t7, $t6, p_reset
    nop
    addi    $t1, $t1, 1
    j       p_upd
    nop
p_reset:
    li      $t1, 1
p_upd:
    bge     $t1, $t2, p_chk
    nop
    move    $t2, $t1
p_chk:
    addi    $t3, $t3, 1
    j       p_loop
    nop
p_ret:
    sll     $v0, $t2, 2
    jr      $ra
    nop