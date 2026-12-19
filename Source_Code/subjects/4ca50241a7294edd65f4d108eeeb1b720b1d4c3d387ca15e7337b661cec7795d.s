probe:
    # Save $s0 to preserve it as per requirements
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
    bgez    $t1, p_done        # If signs match, no overflow
    nop
    
    # Overflow occurred:
    # If $a0 (and $a1) is positive, result is 0x7FFFFFFF
    # If $a0 (and $a1) is negative, result is 0x80000000
    lui     $v0, 0x8000
    bltz    $a0, p_done        # If negative, return 0x80000000
    nop
    
    # If positive, return 0x7FFFFFFF
    li      $v0, 0x7FFFFFFF
    
p_done:
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop