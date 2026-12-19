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
    add     $t3, $t0, 4
    sll     $t3, $t3, 2
    add     $t3, $t3, $a0
    lw      $t4, 0($t3)
    slt     $t5, $t2, $t4
    beq     $t5, $zero, p_next
    nop
    li      $v0, 0
    j       p_ret
    nop
p_next:
    add     $t0, $t0, 4
    blt     $t0, $a1, p_loop
    nop
p_ret:
    jr      $ra
    nop