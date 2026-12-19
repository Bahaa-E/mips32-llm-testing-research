probe:
    beq     $a0, $zero, p_zero
    nop
    li      $v0, 32
    li      $t0, 1
p_loop:
    beq     $a0, $zero, p_done
    nop
    and     $t1, $a0, $t0
    bne     $t1, $zero, p_done
    nop
    addiu   $v0, $v0, -1
    srl     $a0, $a0, 1
    j       p_loop
    nop
p_done:
    jr      $ra
    nop
p_zero:
    li      $v0, 32
    jr      $ra
    nop