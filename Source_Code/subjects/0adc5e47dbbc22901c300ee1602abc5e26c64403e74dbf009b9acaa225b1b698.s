probe:
    # Preserve necessary registers
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle absolute value: if x < 0, x = -x
    move    $t0, $a0
    bgez    $t0, p_abs_done
    nop
    subu    $t0, $zero, $t0
p_abs_done:

    li      $v0, 0          # Result sum
    li      $t1, 1          # Sign toggle (1 for +, -1 for -)
    li      $t2, 10         # Divisor

p_loop:
    # Extract units digit: digit = x % 10
    divu    $t0, $t2
    mfhi    $t3             # $t3 = digit
    mflo    $t0             # $t0 = x / 10

    # Add/Sub digit: sum += sign * digit
    mul     $t4, $t3, $t1
    addu    $v0, $v0, $t4

    # Flip sign: sign = -sign
    subu    $t1, $zero, $t1

    # Loop if x > 0
    bnez    $t0, p_loop
    nop

    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop