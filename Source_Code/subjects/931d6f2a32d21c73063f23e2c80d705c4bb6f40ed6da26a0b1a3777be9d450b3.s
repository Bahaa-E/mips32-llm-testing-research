probe:
    # Save $s0 to preserve it (as per requirements)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Calculate (x + y)
    # Note: Using addu to allow for potential overflow behavior 
    # consistent with standard MIPS integer arithmetic.
    addu    $s0, $a0, $a1

    # Perform floor division by 2.
    # For signed integers, sra (shift right arithmetic) 
    # correctly handles the floor of division by 2.
    # Example: -3 / 2 = -1.5 -> floor is -2.
    # -3 (11...1101) >> 1 = -2 (11...1110).
    sra     $v0, $s0, 31
    andi    $v0, $v0, 1
    addu    $s0, $s0, $v0
    sra     $v0, $s0, 1

    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop