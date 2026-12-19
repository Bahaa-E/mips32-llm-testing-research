probe:
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    move    $s0, $a0
    move    $s1, $a1
    li      $v0, 0
    li      $s1, 0
p_loop:
    beq     $s1, $a1, p_done
    nop
    sll     $t0, $s1, 2
    addu    $t0, $t0, $s0
    lw      $a0, 0($t0)
    addi    $a1, $s1, 1
    jal     lowmul
    nop
    addu    $v0, $v0, $v1
    addi    $s1, $s1, 1
    j       p_loop
    nop
p_done:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop