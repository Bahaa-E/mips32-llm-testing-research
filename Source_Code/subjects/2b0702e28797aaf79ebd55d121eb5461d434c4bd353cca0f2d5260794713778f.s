probe:
    li      $v0, 1
    ble     $a1, zero, p_ret
    nop
    move    $t0, $a0
    lw      $t1, 0($t0)
    addi    $t2, $t0, 4
    li      $t3, 1
    ble     $a1, $t3, p_ret
    nop
p_loop:
    lw      $t4, 0($t2)
    bge     $t1, $t4, p_next
    nop
    li      $v0, 0
    j       p_ret
    nop
p_next:
    move    $t1, $t4
    addi    $t2, $t2, 4
    bne     $t2, $t0, p_done
    nop
    addi    $t5, $a1, -1
    beq     $t3, $t5, p_done
    nop
    addi    $t3, $t3, 1
    j       p_loop
    nop
p_done:
    li      $v0, 1
p_ret:
    jr      $ra
    nop