probe:
    # Preserve $s0 on stack to use as a temporary register
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Calculate difference: x - y
    subu    $s0, $a0, $a1

    # Check if x >= y (unsigned comparison)
    # If x >= y, the absolute difference is x - y
    sltu    $v0, $a0, $a1
    beq     $v0, $zero, p_done
    nop

    # If x < y, the absolute difference is y - x
    # Equivalent to -(x - y)
    subu    $v0, $zero, $s0

p_done:
    # If we didn't branch, $s0 holds the result (x - y)
    # Move it to $v0 if we didn't already calculate y - x
    bne     $v0, $zero, p_restore
    nop
    move    $v0, $s0

p_restore:
    # Restore $s0 and stack pointer
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop