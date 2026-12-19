probe:
    # Preserve $s0 on stack to use as a temporary register
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Calculate difference: $s0 = x - y
    subu    $s0, $a0, $a1

    # Check if x >= y (signed comparison)
    # If x >= y, the absolute difference is x - y
    # If x < y, the absolute difference is y - x
    slt     $v0, $a0, $a1
    beq     $v0, $zero, p_done
    nop

    # If x < y, result is y - x (which is - (x - y))
    # We can compute this as 0 - (x - y) or simply y - x
    subu    $v0, $a1, $a0

    j       p_exit
    nop

p_done:
    move    $v0, $s0

p_exit:
    # Restore $s0 and stack pointer
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop