probe:
    # Save $s0 to preserve it (used for overflow check)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Perform addition
    addu    $v0, $a0, $a1
    
    # Check for overflow:
    # If signs of a0 and a1 are same, but sign of v0 is different, overflow occurred.
    xor     $t0, $a0, $a1
    bltz    $t0, p_done       # If signs differ, overflow is impossible
    nop
    
    xor     $t0, $v0, $a0
    bltz    $t0, p_overflow   # If result sign differs from operand sign, overflow
    nop
    
    j       p_done
    nop

p_overflow:
    # Determine saturation value based on sign of a0
    # If a0 is negative, result is 0x80000000 (min), else 0x7FFFFFFF (max)
    lui     $v0, 0x8000
    slt     $t0, $a0, $zero
    beq     $t0, $zero, p_pos_sat
    nop
    j       p_done
    nop

p_pos_sat:
    lui     $v0, 0x7FFF
    ori     $v0, $v0, 0xFFFF

p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop