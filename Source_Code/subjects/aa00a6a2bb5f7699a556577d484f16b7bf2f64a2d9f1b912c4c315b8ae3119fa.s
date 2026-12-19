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

    li      $s0, 0          # $s0 = running sum
    li      $t0, 1          # $t0 = sign toggle (1 for +, -1 for -)
    li      $t1, 10         # $t1 = divisor

p_loop:
    divu    $v0, $t1        # hi = remainder, lo = quotient
    mfhi    $t2             # $t2 = current digit
    mflo    $v0             # $v0 = remaining number

    # sum += sign * digit
    mul     $t3, $t2, $t0
    addu    $s0, $s0, $t3

    # toggle sign: t0 = -t0
    subu    $t0, $zero, $t0

    # continue if quotient > 0
    bnez    $v0, p_loop
    nop

    # Move result to return register
    move    $v0, $s0

    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    jr      $ra
    nop