probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    li      $s0, 0
    li      $s1, 32
    move    $t0, $a0
p_loop:
    beq     $s1, $zero, p_done
    nop
    andi    $t1, $t0, 1
    add     $s0, $s0, $t1
    srl     $t0, $t0, 1
    addiu   $s1, $s1, -1
    j       p_loop
    nop
p_done:
    move    $v0, $s0
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop