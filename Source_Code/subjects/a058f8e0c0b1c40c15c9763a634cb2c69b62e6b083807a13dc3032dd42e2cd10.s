probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $s2, 0             # $s2 = distinct count
    li      $t0, 0             # $t0 = outer loop index

p_outer_loop:
    bge     $t0, $s1, p_done   # If $t0 >= length, exit loop
    nop

    lw      $t1, 0($s0)        # $t1 = current element
    move    $t2, $t0           # $t2 = inner loop index
    addiu   $s0, $s0, 4        # Move to next element
    li      $t3, 0             # $t3 = flag for distinctness

p_inner_loop:
    bge     $t2, $s1, p_inner_done # If $t2 >= length, exit inner loop
    nop

    lw      $t4, 0($s0)        # $t4 = element to compare
    addiu   $s0, $s0, 4        # Move to next element
    beq     $t1, $t4, p_mark_not_distinct # If elements are equal, mark not distinct
    nop

    addiu   $t2, $t2, 1        # Increment inner loop index
    j       p_inner_loop       # Continue inner loop
    nop

p_mark_not_distinct:
    addiu   $t3, $t3, 1        # Set flag to indicate not distinct
    j       p_inner_done       # Exit inner loop early
    nop

p_inner_done:
    beqz    $t3, p_increment_count # If flag is 0, element is distinct
    nop
    j       p_next_outer       # Otherwise, proceed to next outer iteration
    nop

p_increment_count:
    addiu   $s2, $s2, 1        # Increment distinct count

p_next_outer:
    addiu   $t0, $t0, 1        # Increment outer loop index
    move    $s0, $a0           # Reset base address for next iteration
    sll     $t5, $t0, 2        # Calculate offset for next element
    add     $s0, $s0, $t5      # Update base address
    j       p_outer_loop       # Continue outer loop
    nop

p_done:
    move    $v0, $s2           # Return distinct count in $v0

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop