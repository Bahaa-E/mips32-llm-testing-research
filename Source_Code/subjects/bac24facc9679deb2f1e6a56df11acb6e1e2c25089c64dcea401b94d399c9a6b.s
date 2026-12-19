probe:
    # Preserve $s0 on the stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Perform addition
    addu    $v0, $a0, $a1

    # Calculate carry out:
    # If (sum < a0), then a carry occurred (unsigned overflow)
    # We use sltu (set less than unsigned) to compare
    sltu    $s0, $v0, $a0
    
    # Move result to $v1 (or just keep in $s0)
    # The prompt asks for the carry in $v1 or similar? 
    # Re-reading: "Return the carry out... as 0 or 1"
    # Usually, if $v0 is the sum, we return carry in $v1.
    # Let's put carry in $v1.
    move    $v1, $s0

    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return
    jr      $ra
    nop