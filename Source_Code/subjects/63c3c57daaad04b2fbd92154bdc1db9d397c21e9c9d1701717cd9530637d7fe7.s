probe:
    # Save $s0 to preserve it (used for overflow checking)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Perform addition
    addu    $v0, $a0, $a1
    
    # Check for overflow:
    # If signs of a0 and a1 are same, but sign of result is different, overflow occurred.
    xor     $t0, $a0, $a1
    bltz    $t0, p_done       # If signs differ, overflow is impossible
    nop
    
    xor     $t0, $v0, $a0
    bgez    $t0, p_done       # If result sign matches operand sign, no overflow
    nop
    
    # Overflow occurred:
    # If a0 is positive, result must be 0x7FFFFFFF
    # If a0 is negative, result must be 0x80000000
    lui     $v0, 0x8000
    slt     $t0, $a0, $zero
    bnez    $t0, p_done
    nop
    
    # If positive overflow, set to 0x7FFFFFFF
    li      $v0, 0x7FFFFFFF
    
p_done:
    # Restore $s0 and return
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop