probe:
    # Preserve $s0 on stack (only one $s register needed for sum)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)

    # Initialize sum to 0
    li      $s0, 0
    
    # Check if length is 0
    blez    $a1, p_done
    nop

p_loop:
    # Load word from array
    lw      $t0, 0($a0)
    nop
    
    # Add to sum (modulo 2^32 is implicit in MIPS add)
    addu    $s0, $s0, $t0
    
    # Decrement length and increment pointer
    addi    $a1, $a1, -1
    addi    $a0, $a0, 4
    
    # Continue if length > 0
    bgtz    $a1, p_loop
    nop

p_done:
    # Move result to return register
    move    $v0, $s0
    
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    # Return to caller
    jr      $ra
    nop