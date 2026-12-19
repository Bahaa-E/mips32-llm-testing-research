probe:
    li      $v0, 0
    blez    $a1, p_ret
    nop
    addi    $t1, $a1, -1
    blez    $t1, p_ret
    nop
    li      $t0, 0
    sll     $t2, $t0, 2
    add     $t2, $a0, $t2
p_loop:
    lw      $t3, 0($t2)
    lw      $t4, 4($t2)
    beq     $t3, $zero, p_next
    nop
    beq     $t4, $zero, p_next
    nop
    slt     $t5, $t3, $zero
    slt     $t6, $t4, $zero
    xor     $t5, $t5, $t6
    add     $v0, $v0, $t5
p_next:
    addi    $t2, $t2, 4
    addi    $t1, $t1, -1
    bnez    $t1, p_loop
    nop
p_ret:
    jr      $ra
    nop