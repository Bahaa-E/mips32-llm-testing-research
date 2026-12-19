probe:
    li      $v0, 1
    li      $t0, 0
    ble     $a1, $t0, p_ret
    nop
    li      $t1, 0
    sll     $t2, $t1, 2
    add     $t3, $a0, $t2
    lw      $t4, 0($t3)
    li      $t1, 1
p_loop:
    bge     $t1, $a1, p_ret
    nop
    sll     $t2, $t1, 2
    add     $t3, $a0, $t2
    lw      $t5, 0($t3)
    ble     $t4, $t5, p_ok
    nop
    li      $v0, 0
    j       p_ret
    nop
p_ok:
    move    $t4, $t5
    addi    $t1, $t1, 1
    j       p_loop
    nop
p_ret:
    jr      $ra
    nop