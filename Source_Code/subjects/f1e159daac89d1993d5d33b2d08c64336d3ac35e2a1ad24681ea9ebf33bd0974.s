probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_sum
    nop
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

p_sum:
    li      $t0, 0
    beq     $a1, $zero, p_done
    nop
p_loop:
    lw      $t1, 0($a0)
    addu    $t0, $t0, $t1
    addiu   $a0, $a0, 4
    addiu   $a1, $a1, -1
    bne     $a1, $zero, p_loop
    nop
p_done:
    move    $v0, $t0
    jr      $ra
    nop