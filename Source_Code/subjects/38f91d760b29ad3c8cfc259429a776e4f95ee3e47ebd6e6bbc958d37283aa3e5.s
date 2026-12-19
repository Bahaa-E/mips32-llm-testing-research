probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # $a0 = x, $a1 = k
    # Rotate Left: (x << k) | (x >> (32 - k))
    
    # Handle k=0 case to avoid shift by 32 (undefined behavior in some architectures)
    beq     $a1, $zero, p_done
    nop
    
    # Calculate (x << k)
    sllv    $v0, $a0, $a1
    
    # Calculate (x >> (32 - k))
    # First, calculate 32 - k
    li      $s0, 32
    subu    $s0, $s0, $a1
    srlv    $t0, $a0, $s0
    
    # Combine results
    or      $v0, $v0, $t0
    
p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    # Return to caller
    jr      $ra
    nop