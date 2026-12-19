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
    li      $s0, 0          # i = 0
    sub     $t1, $a1, 1     # limit = length - 1
    
p_loop:
    # Load current element A[i] and next element A[i+1]
    sll     $t2, $s0, 2     # i * 4
    addu    $t3, $a0, $t2   # base + offset
    lw      $t4, 0($t3)    # A[i]
    lw      $t5, 4($t3)    # A[i+1]
    
    # Check if A[i] > A[i+1] (violates nondecreasing)
    ble     $t4, $t5, p_continue
    nop
    
    # Violation found, set result to 0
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
    
    # Return to caller
    jr      $ra
    nop