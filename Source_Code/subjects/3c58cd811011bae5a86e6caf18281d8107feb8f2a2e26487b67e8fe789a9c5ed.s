probe:
    # Save $s0 to preserve it (used for sign bit tracking)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    addu    $v0, $a0, $a1       # Perform standard addition
    
    # Check for overflow:
    # Overflow occurs if signs of operands are same, 
    # but sign of result is different.
    xor     $t0, $a0, $a1       # $t0 < 0 if signs differ
    bltz    $t0, p_done         # If signs differ, no overflow possible
    nop
    
    xor     $t1, $v0, $a0       # $t1 < 0 if result sign differs from operands
    bltz    $t1, p_overflow     # If signs match but result differs, overflow
    nop
    
    j       p_done
    nop

p_overflow:
    # If $a0 (and $a1) is negative, result should be 0x80000000 (min)
    # If $a0 (and $a1) is positive, result should be 0x7FFFFFFF (max)
    lui     $v0, 0x8000         # Load 0x80000000
    bltz    $a0, p_done         # If negative, return min
    nop
    
    li      $v0, 0x7FFFFFFF     # Load 0x7FFFFFFF

p_done:
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop