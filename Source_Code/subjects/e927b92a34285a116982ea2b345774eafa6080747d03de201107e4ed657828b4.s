probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Calculate sum = x + y
    addu    $s0, $a0, $a1
    
    # Check for overflow/signedness:
    # If the sum is negative, we need to adjust for the floor division
    # because MIPS 'sra' (arithmetic shift) rounds towards negative infinity.
    # However, (x+y)/2 floor is equivalent to (x+y) >> 1 if we handle the carry.
    # For signed 32-bit integers, we use sra to perform arithmetic shift right.
    
    # To handle the floor of (x+y)/2:
    # If (x+y) is odd and negative, (x+y)/2 in C/MIPS truncates towards 0.
    # Floor division requires rounding towards negative infinity.
    # Example: -3 / 2 = -1.5. Floor is -2.
    # MIPS 'sra' on -3 (11...1101) gives -2 (11...1110).
    # This matches the floor requirement perfectly.
    
    sra     $v0, $s0, 1
    
    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    # Return to caller
    jr      $ra
    nop