probe:
    addiu   $sp, $sp, -8
    nop
    sw      $ra, 4($sp)
    nop
    li      $v0, 0
    nop
    li      $t0, 32
    nop
p_loop:
    beq     $t0, $zero, p_done
    nop
    andi    $t1, $a0, 1
    nop
    add     $v0, $v0, $t1
    nop
    srli    $a0, $a0, 1
    nop
    addiu   $t0, $t0, -1
    nop
    j       p_loop
    nop
p_done:
    lw      $ra, 4($sp)
    nop
    addiu   $sp, $sp, 8
    nop
    jr      $ra
    nop