probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $v0, 0             # Initialize result to 0
    li      $s2, 0             # Initialize current run length counter

p_loop:
    beqz    $s1, p_done        # If length is 0, exit loop
    nop

    lw      $t0, 0($s0)        # Load current element into $t0
    beqz    $s2, p_first       # If first element, handle separately
    nop

    lw      $t1, -4($s0)       # Load previous element into $t1
    bne     $t0, $t1, p_newrun # If current != previous, start new run
    nop

    addi    $s2, $s2, 1        # Increment current run length
    b       p_max              # Check if this is the max run
    nop

p_newrun:
    slti    $t2, $s2, 1        # If current run length < 1, no update
    bnez    $t2, p_next        # If true, skip max update
    nop

    b       p_update_max       # Otherwise, update max run length
    nop

p_first:
    addi    $s2, $s2, 1        # Start run length at 1

p_max:
    bgt     $s2, $v0, p_update_max # If current run > max, update max
    nop

p_next:
    addi    $s0, $s0, 4        # Move to next element
    addi    $s1, $s1, -1       # Decrement length
    j       p_loop             # Repeat loop
    nop

p_update_max:
    move    $v0, $s2           # Update max run length
    j       p_next             # Continue to next element
    nop

p_done:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop