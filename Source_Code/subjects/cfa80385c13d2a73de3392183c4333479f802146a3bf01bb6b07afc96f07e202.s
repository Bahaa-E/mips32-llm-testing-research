probe:
    li      $v0, 0
    ble     $a1, $zero, p_ret
    nop
    li      $t0, 1
    move    $t1, $t0
    li      $t2, 1
    addi    $t3, $a0, 4
    add     $t4, $a0, $a1
    addi    $t4, $t4, -4
    beq     $t3, $t4, p_check
    nop
p_loop:
    lw      $t5, 0($t3)
    lw      $t6, 4($t3)
    slt     $t7, $t5, $t6
    beq     $t7, $zero, p_break
    nop
    addi    $t1, $t1, 1
    ble     $t1, $t2, p_upd
    nop
    move    $t2, $t1
p_upd:
    addi    $t3, $t3, 4
    blt     $t3, $t4, p_loop
    nop
p_check:
    ble     $t1, $t2, p_ret
    nop
    move    $t2, $t1
p_break:
    move    $v0, $t2
p_ret:
    jr      $ra
    nop