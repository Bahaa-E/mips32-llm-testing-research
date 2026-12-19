probe:
    # Preserve $s0 (used for loop index)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Initialize return value to 1 (assume true)
    li      $v0, 1
    
    # If length <= 1, it is nondecreasing by definition
    li      $t0, 1
    ble     $a1, $t0, p_done
    nop
    
    # Initialize index i = 0
    li      $s0, 0
    
    # Loop condition: i < length - 1
    sub     $t1, $a1, 1
    
p_loop:
    bge     $s0, $t1, p_done
    nop
    
    # Load array[i] and array[i+1]
    sll     $t2, $s0, 2
    addu    $t3, $a0, $t2
    lw      $t4, 0($t3)
    lw      $t5, 4($t3)
    
    # Check if array[i] > array[i+1]
    ble     $t4, $t5, p_continue
    nop
    
    # Found a decrease, return 0
    li      $v0, 0
    j       p_done
    nop
    
p_continue:
    addi    $s0, $s0, 1
    j       p_loop
    nop
    
p_done:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop