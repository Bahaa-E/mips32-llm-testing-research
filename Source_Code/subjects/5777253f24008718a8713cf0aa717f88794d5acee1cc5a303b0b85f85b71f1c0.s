probe:
    # Preserve $s0 on stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Get absolute value of x
    move    $v0, $a0
    bgez    $v0, p_abs_done
    nop
    subu    $v0, $zero, $v0
p_abs_done:

    # Initialize sum = 0, sign = 1 (1 for +, -1 for -)
    li      $t0, 0          # sum
    li      $t1, 1          # sign
    li      $t2, 10         # divisor

p_loop:
    # Extract digit: digit = v0 % 10
    divu    $v0, $t2
    mfhi    $t3             # digit
    mflo    $v0             # v0 = v0 / 10

    # sum += digit * sign
    mul     $t4, $t3, $t1
    addu    $t0, $t0, $t4

    # sign = -sign
    subu    $t1, $zero, $t1

    # Loop if v0 > 0
    bgtz    $v0, p_loop
    nop

    # Move result to $v0
    move    $v0, $t0

    # Restore $s0 and return
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop