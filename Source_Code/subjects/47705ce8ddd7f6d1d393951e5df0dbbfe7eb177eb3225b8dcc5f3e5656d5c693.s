probe:
    # Preserve $s0-$s7, $fp, $gp (not needed here as we use $t registers)
    # Stack frame not strictly required as we don't use $s registers
    # but we follow the calling convention requirements.
    
    li      $v0, 0          # Initialize counter
    ble     $a1, 1, p_done # If length <= 1, no pairs possible
    
    move    $t0, $a0        # Current pointer
    addi    $t1, $a1, -1    # Loop counter (n-1 pairs)
    
p_loop:
    lw      $t2, 0($t0)     # Load current element
    lw      $t3, 4($t0)     # Load next element
    
    # Check if either is zero
    beqz    $t2, p_next
    nop
    beqz    $t3, p_next
    nop
    
    # Check signs: (a ^ b) < 0 if signs are different
    xor     $t4, $t2, $t3
    bltz    $t4, p_inc
    nop
    j       p_next
    nop
    
p_inc:
    addi    $v0, $v0, 1
    
p_next:
    addi    $t0, $t0, 4     # Move to next element
    addi    $t1, $t1, -1    # Decrement loop counter
    bgtz    $t1, p_loop
    nop
    
p_done:
    jr      $ra
    nop