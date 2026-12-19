probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $a0, 8($sp)

    # Compute abs(x) in $t0
    li      $t1, 0
    slt     $t2, $t1, $a0          # $t2 = 1 if 0 < x (x is positive)
    beq     $t2, $zero, p_abs_neg
    nop
    move    $t0, $a0               # x >= 0, abs = x
    j       p_abs_done
    nop
p_abs_neg:
    nop
    sub     $t0, $zero, $a0        # x < 0, abs = -x

p_abs_done:
    # $t0 = |x|, $t3 = alternating sum, $t4 = sign (+1/-1)
    li      $t3, 0                 # running alternating sum
    li      $t4, 1                 # sign: +1 for units, -1 for tens, ...

p_loop:
    beq     $t0, $zero, p_done
    nop

    # Extract units digit: $t5 = $t0 % 10
    li      $t6, 10
    div     $t0, $t6
    mfhi    $t5                    # $t5 = remainder (digit)
    div     $t0, $t6
    mflo    $t0                    # $t0 = quotient (next number)

    # Add signed digit: $t3 += $t4 * $t5
    mul     $t7, $t4, $t5
    add     $t3, $t3, $t7

    # Flip sign for next digit
    sub     $t4, $zero, $t4

    j       p_loop
    nop

p_done:
    move    $v0, $t3

    lw      $ra, 12($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop