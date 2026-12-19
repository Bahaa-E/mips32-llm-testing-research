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
    andi    $t0, $a0, 1
    nop
    sll     $t0, $t0, $s2
    nop
    or      $s0, $s0, $t0
    nop
    srl     $a0, $a0, 1
    nop
    addi    $s2, $s2, 1
    nop
    addi    $s1, $s1, -1
    nop
    j       p_loop
    nop
p_done:
    move    $v0, $s0
    nop
    lw      $ra, 12($sp)
    nop
    lw      $s0, 8($sp)
    nop
    addu    $sp, $sp, 16
    jr      $ra
    nop