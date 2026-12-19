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
    # If a0 (and a1) is negative, result should be 0x80000000 (min)
    # If a0 (and a1) is positive, result should be 0x7FFFFFFF (max)
    slt     $s0, $a0, $zero    # s0 = 1 if negative
    beq     $s0, $zero, p_pos  # nop
    nop
    
    lui     $v0, 0x8000        # 0x80000000
    j       p_done             # nop
    nop

p_pos:
    lui     $v0, 0x7FFF        # 0x7FFF0000
    ori     $v0, $v0, 0xFFFF   # 0x7FFFFFFF

p_done:
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra                # nop
    nop