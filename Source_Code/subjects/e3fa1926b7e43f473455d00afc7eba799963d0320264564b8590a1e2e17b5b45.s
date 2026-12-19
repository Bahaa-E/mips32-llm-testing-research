probe:
    li      $v0, 0
    beq     $a1, $zero, p_done
    nop
p_loop:
    lw      $t0, 0($a0)
    addu    $v0, $v0, $t0
    addiu   $a0, $a0, 4
    addiu   $a1, $a1, -1
    bne     $a1, $zero, p_loop
    nop
p_done:
    jr      $ra
    nop