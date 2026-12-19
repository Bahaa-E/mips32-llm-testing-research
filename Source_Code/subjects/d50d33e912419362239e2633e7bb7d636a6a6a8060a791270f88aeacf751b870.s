probe:
    # Preserve $s0 on the stack to use as a temporary register
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Calculate difference: $s0 = x - y
    subu    $s0, $a0, $a1
    
    # Check if x >= y (signed comparison)
    slt     $v0, $a0, $a1
    beq     $v0, $zero, p_positive
    nop
    
    # If x < y, result is -(x - y) = y - x
    subu    $v0, $zero, $s0
    j       p_exit
    nop
    
p_positive:
    # If x >= y, result is x - y
    move    $v0, $s0
    
p_exit:
    # Restore $s0 and stack pointer
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    # Return to caller
    jr      $ra
    nop