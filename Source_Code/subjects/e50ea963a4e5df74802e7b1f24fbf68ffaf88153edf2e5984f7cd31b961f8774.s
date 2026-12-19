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
    li      $s0, 1          # sign = 1 (1 for +, -1 for -)
    li      $t1, 10         # divisor

p_loop:
    divu    $t0, $t1        # hi=rem, lo=quot
    mfhi    $t2             # digit
    mflo    $t0             # x = x / 10

    # sum += sign * digit
    mul     $t3, $s0, $t2
    addu    $v0, $v0, $t3

    # sign = -sign
    subu    $s0, $zero, $s0

    # loop if x > 0
    bgtz    $t0, p_loop
    nop

    # Restore registers
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop