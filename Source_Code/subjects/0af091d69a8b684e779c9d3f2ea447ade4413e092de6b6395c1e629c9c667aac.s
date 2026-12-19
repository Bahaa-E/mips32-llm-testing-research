probe:
    # Preserve $s0 on the stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Move arguments to local registers for clarity
    # $a0 = x, $a1 = lo, $a2 = hi
    move    $v0, $a0

    # Check if x < lo
    slt     $t0, $v0, $a1
    beq     $t0, $zero, p_check_hi
    nop

    # x < lo, so return lo
    move    $v0, $a1
    j       p_exit
    nop

p_check_hi:
    # Check if x > hi
    slt     $t0, $a2, $v0
    beq     $t0, $zero, p_exit
    nop

    # x > hi, so return hi
    move    $v0, $a2

p_exit:
    # Restore $s0 and return
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop