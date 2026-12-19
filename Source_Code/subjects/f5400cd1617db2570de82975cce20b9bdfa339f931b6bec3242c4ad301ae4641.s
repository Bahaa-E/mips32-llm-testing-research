probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    move    $s0, $a0
    li      $s1, 0
    li      $v0, 0
p_loop:
    beq     $s0, $zero, p_done
    nop
    and     $t0, $s0, 1
    nop
    add     $v0, $v0, $t0
    nop
    srli    $s0, $s0, 1
    nop
    addiu   $s1, $s1, 1
    nop
    j       p_loop
    nop
p_done:
    lw      $ra, 20($sp)
    lw      $s1, 12($sp)
    lw      $s0, 16($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop