probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    li      $v0, 0
    li      $t0, 32
p_loop:
    beq     $t0, $zero, p_done
    nop
    andi    $t1, $a0, 1
    add     $v0, $v0, $t1
    nop
    srli    $a0, $a0, 1
    nop
    addiu   $t0, $t0, -1
    j       p_loop
    nop
p_done:
    lw      $ra, 20($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop