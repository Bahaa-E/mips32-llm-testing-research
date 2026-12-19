probe:
    # Preserve $s registers used for local state
    subu    $sp, $sp, 24
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $ra, 20($sp)

    li      $v0, 0          # Initialize max_diff = 0
    ble     $a1, 1, p_done  # If length < 2, return 0
    
    move    $s0, $a0        # $s0 = base address
    move    $s1, $a1        # $s1 = length
    li      $s2, 0          # $s2 = i (outer loop index)

p_outer:
    addu    $t0, $s2, 1     # $s3 = j (inner loop index)
    move    $s3, $t0
    
p_inner:
    # Load a[i]
    sll     $t1, $s2, 2
    addu    $t1, $t1, $s0
    lw      $s4, 0($t1)     # $s4 = a[i]
    
    # Load a[j]
    sll     $t1, $s3, 2
    addu    $t1, $t1, $s0
    lw      $t2, 0($t1)     # $t2 = a[j]
    
    # Calculate diff = a[i] - a[j]
    sub     $t3, $s4, $t2
    
    # If diff > max_diff, update max_diff
    ble     $t3, $v0, p_next_j
    nop
    move    $v0, $t3
    
p_next_j:
    addu    $s3, $s3, 1
    blt     $s3, $s1, p_inner
    nop
    
    addu    $s2, $s2, 1
    subu    $t0, $s1, 1
    blt     $s2, $t0, p_outer
    nop

p_done:
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $ra, 20($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop