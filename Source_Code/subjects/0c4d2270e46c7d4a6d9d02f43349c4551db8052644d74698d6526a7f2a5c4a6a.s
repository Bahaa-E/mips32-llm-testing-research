probe:
    li      $v0, 0
    ble     $a1, $zero, p_ret
    nop
    li      $s0, 1
    li      $s1, 1
    addi    $s2, $zero, 1
    add     $t0, $zero, $zero
    sll     $t1, $s2, 2
    add     $t1, $a0, $t1
p_loop:
    lw      $t2, 0($t1)
    lw      $t3, -4($t1)
    slt     $t4, $t3, $t2
    beq     $t4, $zero, p_reset
    nop
    addi    $s1, $s1, 1
    slt     $t4, $s0, $s1
    beq     $t4, $zero, p_skip
    nop
    move    $s0, $s1
    move    $s2, $t0
p_skip:
    addi    $t1, $t1, 4
    addi    $t0, $t0, 1
    blt     $t0, $a1, p_loop
    nop
    j       p_ret
    nop
p_reset:
    li      $s1, 1
    addi    $t1, $t1, 4
    addi    $t0, $t0, 1
    blt     $t0, $a1, p_loop
    nop
p_ret:
    jr      $ra
    nop