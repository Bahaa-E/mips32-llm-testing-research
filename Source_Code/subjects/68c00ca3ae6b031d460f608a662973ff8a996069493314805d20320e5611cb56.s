probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 8
    sw      $s0, 0($sp)
    
    # Initialize: max_so_far = 0 (empty subarray allowed)
    # current_max = 0
    li      $v0, 0
    li      $s0, 0
    
    # Check if length is 0
    blez    $a1, p_done
    nop
    
    li      $t0, 0          # loop index i = 0
p_loop:
    beq     $t0, $a1, p_done
    nop
    
    # Load array[i]
    sll     $t1, $t0, 2     # i * 4
    addu    $t1, $t1, $a0
    lw      $t2, 0($t1)
    
    # current_max = max(array[i], current_max + array[i])
    addu    $t3, $s0, $t2   # t3 = current_max + array[i]
    move    $s0, $t2        # assume array[i] is larger
    bge     $s0, $t3, p_skip_add
    nop
    move    $s0, $t3        # current_max = t3
p_skip_add:
    
    # max_so_far = max(max_so_far, current_max)
    bge     $v0, $s0, p_skip_max
    nop
    move    $v0, $s0
p_skip_max:
    
    addi    $t0, $t0, 1
    j       p_loop
    nop

p_done:
    # Restore $s0
    lw      $s0, 0($sp)
    addu    $sp, $sp, 8
    jr      $ra
    nop