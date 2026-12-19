probe:
    # Save $s0 to stack to preserve it
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Perform addition
    addu    $v0, $a0, $a1

    # Carry out logic:
    # If the sum is less than either operand, a carry occurred.
    # We use $s0 as a temporary register.
    sltu    $s0, $v0, $a0
    
    # If $v0 < $a0, $s0 is 1 (carry).
    # If $v0 >= $a0, $s0 is 0.
    # This is sufficient for unsigned addition.
    move    $v1, $s0

    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return result in $v0, carry in $v1
    # Note: The prompt asks to return the carry as 0 or 1.
    # Standard convention is $v0 for result, $v1 for secondary return.
    jr      $ra
    nop