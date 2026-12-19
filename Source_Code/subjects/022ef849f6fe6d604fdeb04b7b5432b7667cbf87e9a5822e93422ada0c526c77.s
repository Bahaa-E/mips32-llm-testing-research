probe:
    # Preserve $s0 on stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Handle absolute value: if x < 0, x = -x
    move    $v0, $a0
    bgez    $v0, p_abs_done
    nop
    negu    $v0, $v0
p_abs_done:

    # Initialize: $s0 = sum, $t0 = sign (1 for positive, -1 for negative)
    li      $s0, 0
    li      $t0, 1
    li      $t1, 10

p_loop:
    # Extract units digit: digit = x % 10
    divu    $v0, $t1
    mfhi    $t2
    mflo    $v0
    
    # Add/sub digit: sum += digit * sign
    mul     $t3, $t2, $t0
    addu    $s0, $s0, $t3
    
    # Flip sign: sign = -sign
    negu    $t0, $t0
    
    # Loop if x > 0
    bnez    $v0, p_loop
    nop
    
    # Return result
    move    $v0, $s0
    
    # Restore $s0 and return
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop