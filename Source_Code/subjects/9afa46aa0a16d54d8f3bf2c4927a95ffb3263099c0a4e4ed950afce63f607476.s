probe:
    # Save $s0 to preserve it (as per requirements)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Load arguments into registers for comparison
    move    $s0, $a0
    move    $t0, $a1

    # Compare unsigned: if x < y, return -1
    bltu    $s0, $t0, p_less
    nop

    # Compare unsigned: if x > y, return 1
    bgtu    $s0, $t0, p_greater
    nop

    # If equal, return 0
    li      $v0, 0
    j       p_exit
    nop

p_less:
    li      $v0, -1
    j       p_exit
    nop

p_greater:
    li      $v0, 1
    j       p_exit
    nop

p_exit:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop