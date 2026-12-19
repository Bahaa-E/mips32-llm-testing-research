probe:
    # Save $s0 to preserve it (as per requirements)
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Kadane's Algorithm:
    # max_so_far = 0 (empty subarray allowed)
    # current_max = 0
    li      $v0, 0
    li      $s0, 0
    
    # Loop setup
    li      $t0, 0          # index i = 0
p_loop:
    bge     $t0, $a1, p_end
    nop
    
    # Load array[i]
    sll     $t1, $t0, 2     # i * 4
    addu    $t1, $t1, $a0
    lw      $t2, 0($t1)
    
    # current_max = max(0, current_max + array[i])
    addu    $s0, $s0, $t2
    bgez    $s0, p_check_max
    nop
    li      $s0, 0
    
p_check_max:
    # max_so_far = max(max_so_far, current_max)
    ble     $s0, $v0, p_next
    nop
    move    $v0, $s0
    
p_next:
    addi    $t0, $t0, 1
    j       p_loop
    nop
    
p_end:
    # Restore $s0 and stack
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop