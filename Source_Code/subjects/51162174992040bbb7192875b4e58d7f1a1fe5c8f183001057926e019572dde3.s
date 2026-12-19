probe:
    # Save $s0 to preserve it, as we need a register for the loop
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Initialize return value to 1 (assume nondecreasing)
    li      $v0, 1
    
    # If length <= 1, it is trivially nondecreasing
    li      $t0, 1
    ble     $a1, $t0, p_done
    nop
    
    # Initialize loop counter
    li      $s0, 0
    # Calculate limit: length - 1
    sub     $t1, $a1, 1
    
p_loop:
    # Load current element A[i]
    sll     $t2, $s0, 2
    addu    $t2, $t2, $a0
    lw      $t3, 0($t2)
    nop
    
    # Load next element A[i+1]
    lw      $t4, 4($t2)
    nop
    
    # Check if A[i] > A[i+1]
    ble     $t3, $t4, p_continue
    nop
    
    # If A[i] > A[i+1], not nondecreasing
    li      $v0, 0
    j       p_done
    nop
    
p_continue:
    addi    $s0, $s0, 1
    blt     $s0, $t1, p_loop
    nop
    
p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop