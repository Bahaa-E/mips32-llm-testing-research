probe:
    # Save $s0 to preserve it (used for sign bit checking)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Perform addition
    addu    $v0, $a0, $a1
    
    # Check for overflow:
    # Overflow occurs if signs of operands are same, 
    # but sign of result is different.
    xor     $t0, $a0, $a1      # $t0 < 0 if signs differ
    bltz    $t0, p_done        # If signs differ, no overflow possible
    nop
    
    xor     $t1, $v0, $a0      # $t1 < 0 if result sign differs from operands
    bltz    $t1, p_overflow    # If signs differ, overflow occurred
    nop
    
    j       p_done
    nop

p_overflow:
    # If $a0 (and $a1) is negative, result is underflow (min int)
    # If $a0 (and $a1) is positive, result is overflow (max int)
    lui     $v0, 0x8000        # Load 0x80000000 (min int)
    bltz    $a0, p_done        # If negative, return min int
    nop
    
    lui     $v0, 0x7FFF        # Load 0x7FFFFFFF (max int)
    ori     $v0, $v0, 0xFFFF
    
p_done:
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop