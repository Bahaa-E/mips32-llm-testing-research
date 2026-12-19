probe:
    beq     $a0, $zero, p_zero
    nop
    li      $v0, 32
    li      $t0, 1
p_loop:
    and     $t1, $a0, $t0
    bne     $t1, $zero, p_done
    nop
    sll     $t0, $t0, 1
    addi    $v0, $v0, -1
    bnez    $v0, p_loop
    nop
p_zero:
    li      $v0, 32
p_done:
    jr      $ra
    nop