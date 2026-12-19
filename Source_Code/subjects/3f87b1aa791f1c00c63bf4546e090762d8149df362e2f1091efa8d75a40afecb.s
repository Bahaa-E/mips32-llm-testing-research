probe:
    li      $v0, 0
    li      $t0, 32
p_loop:
    beq     $t0, $zero, p_done
    nop
    andi    $t1, $a0, 1
    add     $v0, $v0, $t1
    nop
    sra     $a0, $a0, 1
    nop
    addi    $t0, $t0, -1
    nop
    j       p_loop
    nop
p_done:
    jr      $ra
    nop