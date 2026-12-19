probe:
    # Preserve $s0 on the stack (only one needed for the calculation)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Calculate x + y
    # Note: Using addu for unsigned/signed addition. 
    # If overflow is a concern, this logic assumes standard 32-bit wrap-around.
    addu    $s0, $a0, $a1

    # Perform floor((x+y)/2)
    # For signed integers, a simple shift right (sra) performs floor division 
    # for positive numbers, but for negative numbers, it rounds towards -inf.
    # To achieve floor((x+y)/2) for all 32-bit integers:
    # If (x+y) is even, sra 1 is correct.
    # If (x+y) is odd and negative, sra 1 rounds down (correct for floor).
    # If (x+y) is odd and positive, sra 1 rounds down (correct for floor).
    # Therefore, a simple arithmetic shift right by 1 is the floor of the division.
    sra     $v0, $s0, 1
    nop

    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return to caller
    jr      $ra
    nop