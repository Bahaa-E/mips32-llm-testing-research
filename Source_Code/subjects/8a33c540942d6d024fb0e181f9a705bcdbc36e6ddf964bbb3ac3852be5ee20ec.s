probe:
    # Save $s0 to preserve it (used for overflow check)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Perform addition
    addu    $v0, $a0, $a1
    
    # Check for overflow:
    # If signs of a0 and a1 are same, but sign of v0 is different, overflow occurred.
    xor     $t0, $a0, $a1      # t0 < 0 if signs differ (no overflow possible)
    bltz    $t0, p_done        # nop
    nop
    
    xor     $t1, $v0, $a0      # t1 < 0 if result sign differs from operand sign
    bltz    $t1, p_overflow    # nop
    nop
    
    j       p_done             # nop
    nop

p_overflow:
    # If a0 > 0, result is positive overflow (max int: 0x7FFFFFFF)
    # If a0 < 0, result is negative overflow (min int: 0x80000000)
    slt     $t0, $a0, $zero
    beq     $t0, $zero, p_pos_sat # nop
    nop
    
    lui     $v0, 0x8000        # 0x80000000
    j       p_done             # nop
    nop

p_pos_sat:
    lui     $v0, 0x7FFF
    ori     $v0, $v0, 0xFFFF   # 0x7FFFFFFF

p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra                # nop
    nop