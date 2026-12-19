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

    move    $s0, $a0        # Current pointer
    move    $s1, $a1        # Remaining count
    sub     $s1, $s1, 1     # We compare N-1 pairs

p_loop:
    lw      $s2, 0($s0)     # Load current element
    lw      $s3, 4($s0)     # Load next element
    
    slt     $t0, $s2, $s3   # If s2 < s3, t0 = 1
    beq     $t0, $zero, p_next
    nop
    
    addiu   $v0, $v0, 1     # Increment counter

p_next:
    addiu   $s0, $s0, 4     # Advance pointer
    subiu   $s1, $s1, 1     # Decrement loop counter
    bgtz    $s1, p_loop
    nop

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
    addiu   $sp, $sp, 32
    
    jr      $ra
    nop