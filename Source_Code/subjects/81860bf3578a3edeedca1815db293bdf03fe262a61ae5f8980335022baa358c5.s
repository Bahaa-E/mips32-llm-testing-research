probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $v0, 0             # Initialize result counter to 0
    li      $s2, 0             # Initialize loop index to 0

p_loop:
    bge     $s2, $s1, p_end    # If index >= length, exit loop
    nop

    sll     $t0, $s2, 2        # Calculate offset: index * 4
    add     $t0, $s0, $t0      # $t0 = address of current element
    lw      $t1, 0($t0)        # Load current element into $t1

    addi    $t2, $s2, 1        # Calculate next index
    bge     $t2, $s1, p_loop_end # If next index >= length, skip comparison
    nop

    sll     $t3, $t2, 2        # Calculate offset for next element
    add     $t3, $s0, $t3      # $t3 = address of next element
    lw      $t4, 0($t3)        # Load next element into $t4

    slt     $t5, $t1, $t4      # Check if current < next
    bnez    $t5, p_increment   # If true, increment counter
    nop

p_loop_end:
    addi    $s2, $s2, 1        # Increment loop index
    j       p_loop             # Repeat loop
    nop

p_increment:
    addi    $v0, $v0, 1        # Increment result counter
    j       p_loop_end         # Continue loop
    nop

p_end:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop