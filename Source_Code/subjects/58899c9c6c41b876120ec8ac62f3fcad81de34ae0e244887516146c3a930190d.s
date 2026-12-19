probe:
    # Save $s0 to preserve it (used for overflow check)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Perform addition
    addu    $v0, $a0, $a1
    
    # Check for overflow:
    # If signs of operands are same, but result sign is different, overflow occurred.
    xor     $t0, $a0, $a1      # $t0 < 0 if signs differ
    bltz    $t0, p_done        # If signs differ, no overflow possible
    nop
    
    xor     $t1, $v0, $a0      # $t1 < 0 if result sign differs from operands
    bltz    $t1, p_overflow    # If signs differ, overflow occurred
    nop
    
    j       p_done
    nop

p_overflow:
    # Determine saturation value based on sign of $a0
    # If $a0 is negative, result should be 0x80000000
    # If $a0 is positive, result should be 0x7FFFFFFF
    lui     $v0, 0x7FFF
    ori     $v0, $v0, 0xFFFF    # $v0 = 0x7FFFFFFF
    
    slt     $s0, $a0, $zero    # $s0 = 1 if $a0 < 0
    beq     $s0, $zero, p_done
    nop
    
    lui     $v0, 0x8000        # $v0 = 0x80000000

p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    jr      $ra
    nop