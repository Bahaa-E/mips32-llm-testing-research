probe:
    subu    $sp, $sp, 8
    sw      $ra, 4($sp)
    sw      $a1, 0($sp)
    andi    $a1, $a1, 31
    beq     $a1, $zero, p_ret
    nop
    sllv    $v0, $a0, $a1
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop
p_ret:
    move    $v0, $a0
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop