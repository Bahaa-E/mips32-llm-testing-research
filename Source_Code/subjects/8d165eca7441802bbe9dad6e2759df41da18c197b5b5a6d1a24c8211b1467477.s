probe:
    # Preserve registers
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $ra, 4($sp)

    # Handle absolute value
    move    $t0, $a0
    bgez    $t0, p_abs_done
    nop
    subu    $t0, $zero, $t0
p_abs_done:

    li      $v0, 0          # Result accumulator
    li      $t1, 1          # Sign toggle (1 for +, -1 for -)
    li      $t2, 10         # Divisor

p_loop:
    divu    $t0, $t2        # Divide by 10
    mfhi    $t3             # Remainder (digit)
    mflo    $t0             # Quotient

    # Add/Sub based on sign toggle
    mul     $t4, $t3, $t1
    addu    $v0, $v0, $t4

    # Flip sign: 1 -> -1, -1 -> 1
    subu    $t1, $zero, $t1

    # Loop if quotient > 0
    bnez    $t0, p_loop
    nop

    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop