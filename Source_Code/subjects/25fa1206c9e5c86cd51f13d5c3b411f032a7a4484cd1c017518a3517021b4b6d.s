probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $a0, 16($sp)

    # Compute abs(x) in $t0
    mov     $t0, $a0
    bgez    $t0, p_abs_done
     nop
    sub     $t0, $zero, $t0
p_abs_done:

    # Initialize: $t1 = sum, $t2 = sign (+1), $t3 = counter
    li      $t1, 0
    li      $t2, 1
    li      $t3, 0

p_loop:
    # Extract lowest byte of $t0 into $t4
    and     $t4, $t0, 0xFF
    srli    $t0, $t0, 8

    # Compute digit = ($t4 % 10) * $t2
    li      $t5, 10
    div     $t4, $t5
    mflo    $t6              # $t6 = $t4 / 10 (quotient)
    mfhi    $t7              # $t7 = $t4 % 10 (remainder)
    mul     $t7, $t7, $t2    # $t7 = remainder * sign

    # Add signed digit to sum
    add     $t1, $t1, $t7

    # Flip sign for next digit
    sub     $t2, $zero, $t2

    # Increment counter
    addiu   $t3, $t3, 1

    # If counter < 4 and $t0 != 0, continue
    li      $t5, 4
    blt     $t3, $t5, p_loop
     nop
    bnez    $t0, p_loop
     nop

    # Return result
    mov     $v0, $t1
    lw      $ra, 20($sp)
    addiu   $sp, $sp, 24
    jr      $ra
     nop