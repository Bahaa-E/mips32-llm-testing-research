probe:
    # Save $s0 to stack to use as a temporary register
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # $a0 = x, $a1 = k
    # Rotate left: (x << k) | (x >> (32 - k))
    
    # Handle k=0 case to avoid shift-by-32 undefined behavior
    beq     $a1, $zero, p_done
    nop
    
    # Calculate left part: x << k
    sllv    $v0, $a0, $a1
    
    # Calculate right part: x >> (32 - k)
    li      $s0, 32
    subu    $s0, $s0, $a1
    srlv    $s0, $a0, $s0
    
    # Combine parts
    or      $v0, $v0, $s0
    
    j       p_exit
    nop

p_done:
    move    $v0, $a0

p_exit:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop