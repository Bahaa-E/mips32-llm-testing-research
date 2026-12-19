probe:
    # Preserve $s0 on stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Get absolute value of x
    move    $v0, $a0
    bgez    $v0, p_abs_done
    nop
    negu    $v0, $v0
p_abs_done:

    li      $s0, 0          # $s0 will hold the alternating sum
    li      $t0, 10         # Divisor for digit extraction
    li      $t1, 1          # Sign toggle (1 for positive, -1 for negative)

p_loop:
    divu    $v0, $t0        # Divide by 10
    mfhi    $t2             # $t2 = digit
    mflo    $v0             # $v0 = remaining number

    # Multiply digit by sign toggle
    mul     $t3, $t2, $t1
    addu    $s0, $s0, $t3   # Add to sum

    # Flip sign toggle: 1 -> -1, -1 -> 1
    negu    $t1, $t1

    # Check if number is exhausted
    bnez    $v0, p_loop
    nop

    # Move result to $v0
    move    $v0, $s0

    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    jr      $ra
    nop