probe:
    li  $v0, 1
    ble $a1, $zero, p_ret
    nop
    li  $t0, 0
p_loop:
    addi    $t1, $t0, 1
    bge     $t1, $a1, p_ret
    nop
    sll     $t2, $t0, 2
    add     $t3, $a0, $t2
    lw      $t4, 0($t3)
    lw      $t5, 4($t3)
    ble     $t4, $t5, p_next
    nop
    li      $v0, 0
    j       p_ret
    nop
p_next:
    move    $t0, $t1
    j       p_loop
    nop
p_ret:
    jr      $ra
    nop