probe:
    # Save $s0 to preserve it, as we need a register for the loop
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Initialize return value to 1 (assume true)
    li      $v0, 1
    
    # If length <= 1, it is trivially nondecreasing
    li      $t0, 1
    ble     $a1, $t0, p_done
    nop
    
    # Initialize loop counter
    li      $s0, 0
    
p_loop:
    # Calculate index i and i+1
    sll     $t0, $s0, 2
    addu    $t1, $a0, $t0
    lw      $t2, 0($t1)      # array[i]
    lw      $t3, 4($t1)      # array[i+1]
    
    # Check if array[i] > array[i+1]
    ble     $t2, $t3, p_continue
    nop
    
    # Found a decrease, return 0
    li      $v0, 0
    j       p_done
    nop
    
p_continue:
    addi    $s0, $s0, 1
    addi    $t0, $a1, -1
    blt     $s0, $t0, p_loop
    nop
    
p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop