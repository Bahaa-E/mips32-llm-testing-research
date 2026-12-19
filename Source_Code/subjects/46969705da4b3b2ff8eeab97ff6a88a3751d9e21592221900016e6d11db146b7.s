probe:
    li      $v0, 1
    ble     $a1, $zero, p_ret
    nop
    li      $t0, 0
    sll     $t1, $a1, 2
    add     $t1, $a0, $t1
    sub     $t1, $t1, 4
p_loop:
    lw      $t2, 0($a0)
    lw      $t3, 4($a0)
    slt     $t4, $t3, $t2
    bne     $t4, $zero, p_ret0
    nop
    add     $a0, $a0, 4
    addi    $t0, $t0, 1
    bne     $t0, $a1, p_loop
    nop
p_ret:
    jr      $ra
    nop
p_ret0:
    li      $v0, 0
    jr      $ra
    nop