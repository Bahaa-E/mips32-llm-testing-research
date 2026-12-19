probe:
    # Preserve $s0 on stack to use as a temporary register
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Calculate difference: x - y
    subu    $s0, $a0, $a1

    # Check if x >= y (unsigned comparison)
    # If x >= y, the absolute difference is x - y
    # If x < y, the absolute difference is y - x
    sltu    $t0, $a0, $a1
    beq     $t0, $zero, p_done
    nop

    # If x < y, result is y - x (which is - (x - y))
    subu    $s0, $zero, $s0

p_done:
    # Move result to $v0
    move    $v0, $s0

    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop