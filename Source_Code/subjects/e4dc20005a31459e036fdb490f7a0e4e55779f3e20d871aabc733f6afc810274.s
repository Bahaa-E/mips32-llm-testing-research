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
    
    # Use $s0 as the count of unique elements found
    # Use $s1 as the outer loop index (i)
    # Use $s2 as the inner loop index (j)
    li      $s0, 0
    li      $s1, 0

p_outer:
    # Load array[i]
    sll     $t0, $s1, 2
    addu    $t0, $t0, $a0
    lw      $t1, 0($t0)     # current element

    # Check if array[i] is unique by looking at array[0...i-1]
    li      $s2, 0
p_inner:
    beq     $s2, $s1, p_is_unique
    nop
    sll     $t2, $s2, 2
    addu    $t2, $t2, $a0
    lw      $t3, 0($t2)
    beq     $t1, $t3, p_next_outer
    nop
    addi    $s2, $s2, 1
    j       p_inner
    nop

p_is_unique:
    addi    $s0, $s0, 1

p_next_outer:
    addi    $s1, $s1, 1
    blt     $s1, $a1, p_outer
    nop

    move    $v0, $s0

p_done:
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