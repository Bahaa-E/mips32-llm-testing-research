probe:
    beq     $a0, $zero, p_zero
    nop
    li      $v0, 0
    li      $t0, 32
    and     $t1, $a0, 1
    bne     $t1, $zero, p_done
    nop
p_loop:
    addi    $t0, $t0, -1
    srl     $a0, $a0, 1
    and     $t1, $a0, 1
    bne     $t1, $zero, p_done
    nop
    bne     $t0, $zero, p_loop
    nop
p_zero:
    li      $v0, 32
p_done:
    jr      $ra
    nop