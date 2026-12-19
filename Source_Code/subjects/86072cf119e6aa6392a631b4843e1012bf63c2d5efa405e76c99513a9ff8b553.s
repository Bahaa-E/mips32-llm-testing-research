probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    li      $v0, 0
    li      $t0, 32
p_loop:
    beq     $t0, $zero, p_done
    nop
    andi    $t1, $a0, 1
    nop
    beq     $t1, $zero, p_skip
    nop
    addi    $v0, $v0, 1
    nop
p_skip:
    srli    $a0, $a0, 1
    nop
    addi    $t0, $t0, -1
    nop
    j       p_loop
    nop
p_done:
    lw      $ra, 20($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop