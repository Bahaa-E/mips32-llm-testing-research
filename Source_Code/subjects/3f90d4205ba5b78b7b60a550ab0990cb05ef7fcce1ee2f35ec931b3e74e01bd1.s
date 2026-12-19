probe:
    # Preserve $s0 on the stack (only one needed for logic)
    addi    $sp, $sp, -4
    sw      $s0, 0($sp)

    # Move arguments to local registers for clarity
    move    $s0, $a0    # x
    move    $t0, $a1    # lo
    move    $t1, $a2    # hi

    # Check if x < lo
    slt     $t2, $s0, $t0
    beq     $t2, $zero, p_check_hi
    nop

    # x < lo, return lo
    move    $v0, $t0
    j       p_exit
    nop

p_check_hi:
    # Check if x > hi
    slt     $t2, $t1, $s0
    beq     $t2, $zero, p_in_range
    nop

    # x > hi, return hi
    move    $v0, $t1
    j       p_exit
    nop

p_in_range:
    # lo <= x <= hi, return x
    move    $v0, $s0

p_exit:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addi    $sp, $sp, 4
    
    # Return to caller
    jr      $ra
    nop