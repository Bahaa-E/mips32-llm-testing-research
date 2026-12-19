probe:
    # Save $s0 to preserve it (as per requirements)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Calculate x + y
    addu    $s0, $a0, $a1

    # Check for overflow/sign to handle floor division correctly
    # If (x+y) is non-negative, srl 1 is equivalent to floor((x+y)/2)
    # If (x+y) is negative, we need to handle the arithmetic shift
    sra     $v0, $s0, 1

    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8

    # Return
    jr      $ra
    nop