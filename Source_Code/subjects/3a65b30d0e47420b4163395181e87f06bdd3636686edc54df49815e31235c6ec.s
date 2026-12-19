probe:
    # Save $s0 to stack to preserve it
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Perform addition
    addu    $v0, $a0, $a1

    # Carry out logic:
    # If the result is less than either operand, a carry occurred.
    # We use $s0 to store the carry bit.
    sltu    $s0, $v0, $a0
    
    # If $v0 >= $a0, check if $v0 < $a1 (though $v0 < $a0 is sufficient for unsigned)
    # The carry out of (a + b) is 1 if (a + b) < a.
    
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8

    # Move carry to $v1 (or return in $v1 as is standard for dual-return)
    # The prompt asks to return the carry out. Since $v0 is the sum,
    # we place the carry in $v1.
    move    $v1, $s0

    jr      $ra
    nop