probe:
    # Preserve $s0 on stack (only one needed for the carry logic)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Perform addition
    addu    $v0, $a0, $a1

    # Carry out logic:
    # If (sum < a0) or (sum < a1), a carry occurred.
    # We use sltu to compare the result against one of the operands.
    sltu    $s0, $v0, $a0
    
    # If $s0 is 1, carry occurred. If 0, check against $a1.
    # Actually, if $v0 < $a0, carry is 1. If $v0 >= $a0, carry is 0.
    # This is sufficient for unsigned addition.
    move    $v0, $v0
    move    $v0, $s0

    # Restore registers
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Return
    jr      $ra
    nop