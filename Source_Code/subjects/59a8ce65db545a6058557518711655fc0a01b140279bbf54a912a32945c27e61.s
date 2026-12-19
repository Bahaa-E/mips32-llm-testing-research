probe:
    # Preserve $s0 on the stack (only one needed for the calculation)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Calculate x + y
    # Note: Using addu for unsigned/signed addition. 
    # If overflow is a concern for signed, use add.
    addu    $s0, $a0, $a1

    # Perform floor((x+y)/2)
    # For signed integers, sra (shift right arithmetic) 
    # correctly handles the floor division for both positive and negative results.
    sra     $v0, $s0, 1

    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop