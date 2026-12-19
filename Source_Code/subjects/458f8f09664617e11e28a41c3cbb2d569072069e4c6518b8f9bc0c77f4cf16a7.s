probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Initialize return value to 1 (assume nondecreasing)
    li      $v0, 1
    
    # If length <= 1, it is trivially nondecreasing
    li      $t0, 1
    ble     $a1, $t0, p_done
    nop
    
    # Initialize loop counter
    li      $s0, 0          # $s0 = index i
    sub     $t1, $a1, 1      # $t1 = length - 1
    
p_loop:
    # Load A[i] and A[i+1]
    sll     $t2, $s0, 2      # $t2 = i * 4
    addu    $t3, $a0, $t2    # $t3 = &A[i]
    lw      $t4, 0($t3)      # $t4 = A[i]
    lw      $t5, 4($t3)      # $t5 = A[i+1]
    
    # Check if A[i] > A[i+1]
    ble     $t4, $t5, p_continue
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