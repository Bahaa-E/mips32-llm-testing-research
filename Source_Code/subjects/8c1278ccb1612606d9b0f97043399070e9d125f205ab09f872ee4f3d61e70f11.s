probe:
    li      $v0, 1
    ble     $a1, $zero, p_ret
    nop
    li      $t0, 0
p_loop:
    add     $t1, $a0, $t0
    sll     $t1, $t1, 2
    add     $t1, $t1, $a0
    lw      $t2, 0($t1)
    beq     $t0, $zero, p_next
    nop
    slt     $t3, $t4, $t2
    bne     $t3, $zero, p_ret0
    nop
p_next:
    move    $t4, $t2
    addi    $t0, $t0, 1
    blt     $t0, $a1, p_loop
    nop
p_ret:
    jr      $ra
    nop
p_ret0:
    li      $v0, 0
    jr      $ra
    nop