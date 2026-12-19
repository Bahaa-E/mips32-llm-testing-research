probe:
    # Save registers to stack
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)

    # Move arguments to local registers for clarity
    move    $t0, $a0    # x
    move    $t1, $a1    # lo
    move    $t2, $a2    # hi

    # Check if x < lo
    slt     $t3, $t0, $t1
    beq     $t3, $zero, p_check_hi
    nop

    # x < lo, return lo
    move    $v0, $t1
    j       p_exit
    nop

p_check_hi:
    # Check if x > hi
    slt     $t3, $t2, $t0
    beq     $t3, $zero, p_in_range
    nop

    # x > hi, return hi
    move    $v0, $t2
    j       p_exit
    nop

p_in_range:
    # lo <= x <= hi, return x
    move    $v0, $t0

p_exit:
    # Restore registers and return
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop