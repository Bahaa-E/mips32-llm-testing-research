probe:
    # Save $s0 to preserve it (used for overflow check)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Perform addition
    addu    $v0, $a0, $a1
    
    # Check for overflow:
    # If signs of a0 and a1 are the same, but result sign is different, overflow occurred.
    xor     $t0, $a0, $a1
    bltz    $t0, p_done       # If signs differ, overflow is impossible
    nop
    
    xor     $t0, $v0, $a0
    bgez    $t0, p_done       # If result sign matches operand sign, no overflow
    nop
    
    # Overflow occurred:
    # If $a0 is negative, result is underflow (return 0x80000000)
    # If $a0 is positive, result is overflow (return 0x7FFFFFFF)
    slt     $s0, $a0, $zero
    beq     $s0, $zero, p_pos_ovf
    nop
    
    lui     $v0, 0x8000
    j       p_done
    nop
    
p_pos_ovf:
    lui     $v0, 0x7FFF
    ori     $v0, $v0, 0xFFFF
    
p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop