probe:
    # Save $s0 to preserve it (used for sign bit tracking)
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
    # Determine saturation value based on sign of operands
    # If $a0 is negative, result is 0x80000000 (min)
    # If $a0 is positive, result is 0x7FFFFFFF (max)
    srl     $s0, $a0, 31       # $s0 = 1 if negative, 0 if positive
    beq     $s0, $zero, p_pos_sat
    nop
    
    lui     $v0, 0x8000        # 0x80000000
    j       p_done
    nop

p_pos_sat:
    lui     $v0, 0x7FFF
    ori     $v0, $v0, 0xFFFF   # 0x7FFFFFFF

p_done:
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop