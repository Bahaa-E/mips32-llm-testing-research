probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $a0, 8($sp)
    sw      $a1, 4($sp)

    # ---- abs(x) in $t0 ----
    li      $t1, 0
    slt     $t2, $t1, $a0          # $t2 = 1 if 0 < x (x is negative)
    nop
    subu    $t0, $t1, $a0          # $t0 = -x
    movz    $t0, $a0, $t2          # if x >= 0, $t0 = x
    nop

    # ---- abs(y) in $t1 ----
    li      $t3, 0
    slt     $t4, $t3, $a1          # $t4 = 1 if 0 < y (y is negative)
    nop
    subu    $t5, $t3, $a1          # $t5 = -y
    movz    $t5, $a1, $t4          # if y >= 0, $t5 = y
    nop
    move    $t1, $t5

    # ---- gcd loop (binary / Stein's algorithm) ----
    # Both $t0 and $t1 are unsigned non-negative.
    # If both are 0 the loop exits with $t0 = 0.

p_loop:
    beq     $t0, $zero, p_done     # a == 0  ->  gcd = b
    nop
    beq     $t1, $zero, p_done     # b == 0  ->  gcd = a
    nop

    # Both non-zero: strip common factors of 2
    beq     $t0, $one,  p_done     # a == 1  ->  gcd = 1
    nop
    beq     $t1, $one,  p_done     # b == 1  ->  gcd = 1
    nop

    # Count trailing zeros of a  ($t2)
    li      $t2, 0
p_ta:
    andi    $t3, $t0, 1
    bne     $t3, $zero, p_tb       # odd bit found
    nop
    srli    $t0, $t0, 1
    addiu   $t2, $t2, 1
    nop
    j       p_ta
    nop

    # Count trailing zeros of b  ($t4)
p_tb:
    li      $t4, 0
p_tz:
    andi    $t3, $t1, 1
    bne     $t3, $zero, p_cmp      # odd bit found
    nop
    srli    $t1, $t1, 1
    addiu   $t4, $t4, 1
    nop
    j       p_tz
    nop

    # Compare odd a and odd b
p_cmp:
    bgeu    $t0, $t1, p_diff       # a >= b
    nop
    move    $t3, $t0               # swap so that $t3 = b, $t0 = a
    move    $t0, $t1
    move    $t1, $t3
    nop

p_diff:
    subu    $t0, $t0, $t1          # a = a - b  (positive, even)
    # $t2 = min(twz_a, twz_b)
    ble     $t2, $t4, p_shift      # twz_a <= twz_b
    nop
    move    $t2, $t4
    nop
p_shift:
    srli    $t0, $t0, $t2          # strip trailing zeros from a-b
    j       p_loop
    nop

p_done:
    move    $v0, $t0

    lw      $ra, 12($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop