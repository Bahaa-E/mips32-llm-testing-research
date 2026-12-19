probe:
    # Preserve $s0 on stack (only register used for accumulation)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Initialize sum to 0
    li      $s0, 0
    
    # Check if length is 0
    beq     $a1, $zero, p_done
    nop
    
p_loop:
    # Load word from array
    lw      $t0, 0($a0)
    nop
    
    # Add to sum (modulo 2^32 is implicit in MIPS 32-bit addition)
    addu    $s0, $s0, $t0
    
    # Increment pointer and decrement length
    addiu   $a0, $a0, 4
    addiu   $a1, $a1, -1
    
    # Loop if length > 0
    bgtz    $a1, p_loop
    nop
    
p_done:
    # Move result to return register
    move    $v0, $s0
    
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addiu   $sp, $sp, 8
    
    # Return to caller
    jr      $ra
    nop