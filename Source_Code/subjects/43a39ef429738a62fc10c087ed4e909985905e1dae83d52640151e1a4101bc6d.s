probe:
    # Preserve $s0 on the stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Perform addition
    addu    $v0, $a0, $a1

    # Calculate carry out:
    # If the result is less than either operand (unsigned), 
    # an overflow/carry occurred.
    sltu    $s0, $v0, $a0
    
    # If $v0 < $a0, $s0 is 1. 
    # If $v0 >= $a0, $s0 is 0.
    # This is the carry out for unsigned addition.
    move    $v1, $s0

    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return
    jr      $ra
    nop