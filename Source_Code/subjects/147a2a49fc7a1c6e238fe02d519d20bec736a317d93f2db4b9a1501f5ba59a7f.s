probe:
    # Preserve $s0-$s7 on the stack (8 registers = 32 bytes)
    subu    $sp, $sp, 32
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    li      $v0, 0          # Initialize counter
    ble     $a1, 1, p_done  # If length <= 1, no adjacent pairs exist
    
    move    $t0, $a0        # Current pointer
    move    $t1, $a1        # Remaining count
    sub     $t1, $t1, 1     # We compare N-1 pairs

p_loop:
    lw      $t2, 0($t0)     # Load current element
    lw      $t3, 4($t0)     # Load next element
    
    slt     $t4, $t2, $t3   # If current < next, $t4 = 1
    add     $v0, $v0, $t4   # Increment counter if strict rise
    
    addiu   $t0, $t0, 4     # Move to next element
    subiu   $t1, $t1, 1     # Decrement loop counter
    bgtz    $t1, p_loop     # Continue if more pairs
    nop                     # Explicit nop after branch

p_done:
    # Restore $s0-$s7
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    addu    $sp, $sp, 32
    
    jr      $ra             # Return to caller
    nop                     # Explicit nop after jump