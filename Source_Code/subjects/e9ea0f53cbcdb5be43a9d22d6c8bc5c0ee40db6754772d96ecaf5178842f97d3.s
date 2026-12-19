probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Handle the zero case: if $a0 == 0, return 32
    li      $v0, 32
    beq     $a0, $zero, p_done
    nop
    
    # Count trailing zeros using a bit-manipulation trick:
    # Isolate the lowest set bit: x & -x
    # Subtract 1: (x & -x) - 1
    # Count leading zeros of that result
    
    neg     $t0, $a0
    and     $t0, $t0, $a0      # $t0 now contains only the lowest set bit
    subu    $t0, $t0, 1        # $t0 now has all bits below the lowest set bit as 1s
    
    # Count leading zeros of $t0 to find the number of trailing zeros
    # clz is a standard MIPS32 instruction
    clz     $v0, $t0
    
    # Subtract from 31 to get the actual count
    li      $t1, 31
    subu    $v0, $t1, $v0

p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    
    # Return to caller
    jr      $ra
    nop