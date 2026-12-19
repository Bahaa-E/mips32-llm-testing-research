probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $v0, 1             # Assume nondecreasing (result = 1)
    li      $s2, 0             # $s2 = index (start at 0)

p_loop:
    bge     $s2, $s1, p_done   # If index >= length, exit loop
    nop

    sll     $t0, $s2, 2        # $t0 = index * 4 (word offset)
    addu    $t0, $s0, $t0      # $t0 = address of current element
    lw      $t1, 0($t0)        # $t1 = current element

    addi    $s2, $s2, 1        # Increment index
    sll     $t2, $s2, 2        # $t2 = (index + 1) * 4 (next word offset)
    addu    $t2, $s0, $t2      # $t2 = address of next element
    lw      $t3, 0($t2)        # $t3 = next element

    slt     $t4, $t3, $t1      # Check if next < current
    bnez    $t4, p_not_nondec  # If next < current, not nondecreasing
    nop

p_next:
    j       p_loop             # Continue to next iteration
    nop

p_not_nondec:
    li      $v0, 0             # Set result to 0 (not nondecreasing)
    j       p_done             # Exit loop
    nop

p_done:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop