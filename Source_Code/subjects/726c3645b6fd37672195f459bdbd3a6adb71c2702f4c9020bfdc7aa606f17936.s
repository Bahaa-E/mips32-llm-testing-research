probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle absolute value: if x < 0, x = -x
    move    $s0, $a0
    bgez    $s0, p_abs_done
    nop
    negu    $s0, $s0
p_abs_done:

    # Initialize sum and sign toggle
    li      $v0, 0          # sum = 0
    li      $t0, 1          # sign = 1 (positive at units digit)
    li      $t1, 10         # divisor

p_loop:
    # Extract digit: digit = x % 10
    divu    $s0, $t1
    mfhi    $t2             # digit
    mflo    $s0             # x = x / 10

    # Add/Sub: sum += sign * digit
    mul     $t3, $t2, $t0
    addu    $v0, $v0, $t3

    # Toggle sign: sign = -sign
    negu    $t0, $t0

    # Loop if x > 0
    bnez    $s0, p_loop
    nop

    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8

    # Return
    jr      $ra
    nop