probe:
    beq     $a0, $zero, p_zero
    nop
    li      $v0, 32
    li      $t0, 1
p_loop:
    and     $t1, $a0, $t0
    bne     $t1, $t0, p_done
    nop
    subu    $v0, $v0, 1
    sll     $t0, $t0, 1
    j       p_loop
    nop
p_done:
    jr      $ra
    nop
p_zero:
    li      $v0, 32
    jr      $ra
    nop