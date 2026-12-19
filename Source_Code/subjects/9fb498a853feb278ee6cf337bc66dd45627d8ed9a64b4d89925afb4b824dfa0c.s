probe:
    li      $v0, 0
    ble     $a1, $zero, p_ret
    nop
    li      $s0, 1
    li      $s1, 1
    addi    $s2, $zero, 1
    addi    $s3, $zero, 0
    add     $t0, $a0, $zero
    add     $t1, $t0, $s2
    lw      $t2, 0($t0)
p_loop:
    bge     $s2, $a1, p_done
    nop
    lw      $t3, 0($t1)
    ble     $t3, $t2, p_reset
    nop
    addi    $s1, $s1, 1
    blt     $s1, $s0, p_upd
    nop
    move    $s0, $s1
    move    $s3, $s2
p_upd:
    addi    $t0, $t0, 4
    addi    $t1, $t1, 4
    move    $t2, $t3
    addi    $s2, $s2, 1
    j       p_loop
    nop
p_reset:
    li      $s1, 1
    addi    $t0, $t0, 4
    addi    $t1, $t1, 4
    move    $t2, $t3
    addi    $s2, $s2, 1
    j       p_loop
    nop
p_done:
    sll     $v0, $s0, 5
    add     $v0, $v0, $s3
p_ret:
    jr      $ra
    nop