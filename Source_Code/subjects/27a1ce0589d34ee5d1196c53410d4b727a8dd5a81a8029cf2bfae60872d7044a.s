probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Move arguments to working registers
    # $a0 = x, $a1 = lo, $a2 = hi
    move    $s0, $a0
    
    # Check if x < lo
    slt     $t0, $s0, $a1
    beq     $t0, $zero, p_check_hi
    nop
    
    # x < lo, return lo
    move    $v0, $a1
    j       p_return
    nop
    
p_check_hi:
    # Check if x > hi
    slt     $t0, $a2, $s0
    beq     $t0, $zero, p_in_range
    nop
    
    # x > hi, return hi
    move    $v0, $a2
    j       p_return
    nop
    
p_in_range:
    # lo <= x <= hi, return x
    move    $v0, $s0
    
p_return:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    # Return to caller
    jr      $ra
    nop