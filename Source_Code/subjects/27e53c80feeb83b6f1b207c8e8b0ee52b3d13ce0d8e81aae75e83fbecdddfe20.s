probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    li      $s0, 0
    li      $s1, 32
    li      $s2, 0
p_loop:
    beq     $s1, $zero, p_done
    nop
    sll     $s2, $s2, 1
    nop
    andi    $t0, $a0, 1
    nop
    or      $s2, $s2, $t0
    nop
    srl     $a0, $a0, 1
    nop
    addiu   $s1, $s1, -1
    addiu   $s0, $s0, 1
    nop
    j       p_loop
    nop
p_done:
    move    $v0, $s2
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop