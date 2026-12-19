probe:
    # Save $s0 to preserve it (as per requirements)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Logic: (x << k) | (x >> (32 - k))
    # If k=0, the shift amount 32 is undefined in MIPS.
    # Handle k=0 case:
    beq     $a1, $zero, p_done
    nop

    # Left part: x << k
    sllv    $t0, $a0, $a1
    
    # Right part: x >> (32 - k)
    # Calculate 32 - k
    li      $t1, 32
    subu    $t1, $t1, $a1
    srlv    $t2, $a0, $t1
    
    # Combine
    or      $v0, $t0, $t2
    j       p_exit
    nop

p_done:
    move    $v0, $a0

p_exit:
    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    # Return
    jr      $ra
    nop