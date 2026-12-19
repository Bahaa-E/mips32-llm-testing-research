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

    li      $v0, 0          # sum = 0
    li      $t1, 1          # sign = 1 (1 for +, -1 for -)
    li      $t2, 10         # divisor

p_loop:
    divu    $t0, $t2        # hi=rem, lo=quot
    mfhi    $t3             # digit = rem
    mflo    $t0             # n = quot

    # sum += sign * digit
    mul     $t4, $t3, $t1
    addu    $v0, $v0, $t4

    # sign = -sign
    subu    $t1, $zero, $t1

    # while n > 0
    bnez    $t0, p_loop
    nop

    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop