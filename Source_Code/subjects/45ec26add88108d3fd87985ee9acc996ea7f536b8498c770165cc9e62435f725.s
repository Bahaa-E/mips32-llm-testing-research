probe:
    # Save $s0 to preserve it (as per requirements)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Calculate x + y
    addu    $s0, $a0, $a1

    # Check for overflow/sign to handle floor division correctly.
    # For (x+y)/2, if (x+y) is negative and odd, 
    # integer division truncates toward zero (e.g., -3/2 = -1),
    # but floor division must return -2.
    
    # Check if sum is negative
    slt     $t0, $s0, $zero
    beq     $t0, $zero, p_positive
    nop

    # If sum is negative, check if it is odd
    andi    $t1, $s0, 1
    beq     $t1, $zero, p_even
    nop

    # If negative and odd, (x+y)/2 - 1
    sra     $v0, $s0, 1
    subu    $v0, $v0, 1
    j       p_exit
    nop

p_positive:
    # Standard arithmetic shift right for positive numbers
    sra     $v0, $s0, 1
    j       p_exit
    nop

p_even:
    # Even numbers (positive or negative) divide cleanly
    sra     $v0, $s0, 1
    j       p_exit
    nop

p_exit:
    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop