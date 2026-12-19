probe:
    # Save registers to stack
    addi    $sp, $sp, -12
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $ra, 8($sp)

    # Get absolute value of x
    move    $t0, $a0
    bgez    $t0, p_abs_done
    nop
    sub     $t0, $zero, $t0
p_abs_done:

    li      $v0, 0          # Result sum
    li      $t1, 1          # Sign toggle (1 for +, -1 for -)
    li      $t2, 10         # Divisor

p_loop:
    divu    $t0, $t2        # Divide by 10
    mfhi    $t3             # Remainder (digit)
    mflo    $t0             # Quotient

    # Apply sign
    mul     $t4, $t3, $t1
    add     $v0, $v0, $t4

    # Flip sign
    sub     $t1, $zero, $t1

    # Check if quotient is 0
    bnez    $t0, p_loop
    nop

    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $ra, 8($sp)
    addi    $sp, $sp, 12

    jr      $ra
    nop