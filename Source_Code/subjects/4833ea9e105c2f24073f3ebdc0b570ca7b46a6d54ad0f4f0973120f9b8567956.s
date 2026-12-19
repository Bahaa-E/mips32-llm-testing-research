probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    li      $s0, 0
    li      $s1, 32
    li      $v0, 0
p_loop:
    beq     $s1, $zero, p_done
    nop
    andi    $t0, $a0, 1
    sll     $s0, $s0, 1
    or      $s0, $s0, $t0
    srl     $a0, $a0, 1
    addi    $s1, $s1, -1
    j       p_loop
    nop
p_done:
    move    $v0, $s0
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addu    $sp, $sp, 16
    jr      $ra
    nop