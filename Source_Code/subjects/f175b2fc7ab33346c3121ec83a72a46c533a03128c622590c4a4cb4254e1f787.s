probe:
    # Preserve $s0-$s7 on the stack
    subu    $sp, $sp, 36        # 36 bytes: 8 regs * 4 + 4 for alignment
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)

    li      $v0, 0              # Initialize counter
    ble     $a1, 1, p_exit      # If length <= 1, no adjacent pairs exist

    move    $s0, $a0            # Current pointer
    move    $s1, $a1            # Remaining count
    sub     $s1, $s1, 1         # We compare i and i+1, so length-1 iterations

p_loop:
    lw      $s2, 0($s0)         # Load current element
    lw      $s3, 4($s0)         # Load next element
    
    slt     $s4, $s2, $s3       # $s4 = 1 if current < next (strict rise)
    add     $v0, $v0, $s4       # Add to counter

    addiu   $s0, $s0, 4         # Move to next element
    subiu   $s1, $s1, 1         # Decrement loop counter
    bgtz    $s1, p_loop         # Continue if elements remain
    nop                         # Explicit nop after branch

p_exit:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    addu    $sp, $sp, 36
    
    jr      $ra                 # Return
    nop                         # Explicit nop after jump