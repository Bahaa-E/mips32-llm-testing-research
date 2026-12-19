probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Handle the zero case: if $a0 is 0, return 32
    li      $v0, 32
    beq     $a0, $zero, p_done
    nop
    
    # Initialize count to 0
    li      $v0, 0
    
    # Loop to count trailing zeros
p_loop:
    # Check if the least significant bit is 1
    andi    $s0, $a0, 1
    bne     $s0, $zero, p_done
    nop
    
    # Shift right logically and increment count
    srl     $a0, $a0, 1
    addiu   $v0, $v0, 1
    
    # Continue loop
    j       p_loop
    nop
    
p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    # Return to caller
    jr      $ra
    nop