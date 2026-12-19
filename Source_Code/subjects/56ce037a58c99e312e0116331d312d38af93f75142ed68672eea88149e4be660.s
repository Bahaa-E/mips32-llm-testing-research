probe:
    # Preserve callee-saved registers
    subu    $sp, $sp, 36
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $ra, 32($sp)

    li      $v0, 0          # Count of distinct values
    blez    $a1, p_done     # If length <= 0, return 0
    
    # Use $s0 as the count of unique elements found so far
    # Use $s1 as the current index in the array
    # Use $s2 as the current element being checked
    # Use $s3 as the inner loop index
    li      $s0, 0
    li      $s1, 0

p_outer_loop:
    beq     $s1, $a1, p_done
    nop
    
    # Load current element
    sll     $t0, $s1, 2
    addu    $t0, $t0, $a0
    lw      $s2, 0($t0)
    
    # Check if s2 is already in the "seen" list (indices 0 to s1-1)
    li      $s3, 0
p_inner_loop:
    beq     $s3, $s1, p_is_unique
    nop
    
    sll     $t0, $s3, 2
    addu    $t0, $t0, $a0
    lw      $t1, 0($t0)
    beq     $t1, $s2, p_next_outer
    nop
    
    addi    $s3, $s3, 1
    j       p_inner_loop
    nop

p_is_unique:
    addi    $s0, $s0, 1

p_next_outer:
    addi    $s1, $s1, 1
    j       p_outer_loop
    nop

p_done:
    move    $v0, $s0
    
    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $ra, 32($sp)
    addu    $sp, $sp, 36
    jr      $ra
    nop