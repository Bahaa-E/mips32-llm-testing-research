probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    li      $s0, 0
    li      $s1, 32
    li      $t0, 1
p_loop:
    beq     $s1, $zero, p_done
    nop
    andi    $t1, $a0, 1
    nop
    sll     $t1, $t1, 31
    nop
    or      $s0, $s0, $t1
    nop
    srli    $a0, $a0, 1
    nop
    slli    $t0, $t0, 1
    nop
    addi    $s1, $s1, -1
    nop
    j       p_loop
    nop
p_done:
    move    $v0, $s0
    nop
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addu    $sp, $sp, 16
    jr      $ra
    nop