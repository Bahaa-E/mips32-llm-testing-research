probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $s2, 0             # $s2 = counter for opposite sign pairs
    li      $v0, 0             # Initialize result to 0

    beqz    $s1, p_done        # If length is 0, skip to done
    nop

    li      $t0, 1             # $t0 = index (start from 1)

p_loop:
    sll     $t1, $t0, 2        # $t1 = index * 4 (word offset)
    add     $t1, $s0, $t1      # $t1 = address of current element
    lw      $t2, 0($t1)        # $t2 = current element

    sll     $t3, $t0, 2        # $t3 = (index - 1) * 4 (previous element offset)
    addiu   $t3, $t3, -4       # Adjust for previous element
    add     $t3, $s0, $t3      # $t3 = address of previous element
    lw      $t4, 0($t3)        # $t4 = previous element

    bgez    $t4, p_no_pair     # If previous element is non-negative, skip
    nop
    bgez    $t2, p_no_pair     # If current element is non-negative, skip
    nop
    b       p_count_pair       # Both elements are negative, check next pair
    nop

p_no_pair:
    bgez    $t4, p_next        # If previous element is non-negative, skip
    nop
    bltz    $t2, p_count_pair  # If current element is positive and previous is negative, count pair
    nop

p_next:
    addiu   $t0, $t0, 1        # Increment index
    blt     $t0, $s1, p_loop   # If index < length, continue loop
    nop
    b       p_done             # Done processing
    nop

p_count_pair:
    addiu   $s2, $s2, 1        # Increment pair counter
    j       p_next             # Continue to next pair
    nop

p_done:
    move    $v0, $s2           # Move result to $v0

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space

    jr      $ra                # Return to caller
    nop