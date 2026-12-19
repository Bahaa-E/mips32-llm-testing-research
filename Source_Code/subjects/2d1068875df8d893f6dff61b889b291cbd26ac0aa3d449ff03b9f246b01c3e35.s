probe:
    # Save caller-saved registers and set up stack alignment
    addiu   $sp, $sp, -24          # Allocate 24 bytes on stack (8-byte aligned)
    sw      $ra, 20($sp)           # Save return address
    sw      $s0, 16($sp)           # Save $s0
    sw      $s1, 12($sp)           # Save $s1
    sw      $s2, 8($sp)            # Save $s2

    # Initialize variables
    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $s2, 0                 # $s2 = max run length (initialize to 0)
    li      $t0, 0                 # $t0 = current run length
    li      $t1, -1                # $t1 = previous value (initialize to invalid)

    # Handle edge case: empty array
    beqz    $s1, p_done            # If length is 0, go to done
    nop

p_loop:
    # Check if we've reached the end of the array
    beqz    $s1, p_update_max      # If length is 0, update max run length
    nop

    # Load current value
    lw      $t2, 0($s0)            # $t2 = current value

    # Compare current value with previous value
    bne     $t2, $t1, p_reset_run  # If different, reset run length
    nop

    # Same value, increment run length
    addi    $t0, $t0, 1            # Increment current run length
    j       p_next                # Go to next iteration
    nop

p_reset_run:
    # Update max run length if necessary
    bgtu    $t0, $s2, p_update_max # If current run > max run, update max run
    nop

    # Reset run length and update previous value
    move    $t1, $t2               # Update previous value
    li      $t0, 1                 # Reset run length to 1
    j       p_next                # Go to next iteration
    nop

p_update_max:
    move    $s2, $t0               # Update max run length
    move    $t1, $t2               # Update previous value
    li      $t0, 1                 # Reset run length to 1

p_next:
    # Move to next element
    addiu   $s0, $s0, 4            # Increment base address
    addi    $s1, $s1, -1           # Decrement length
    j       p_loop                 # Repeat loop
    nop

p_done:
    # Restore saved registers and return
    move    $v0, $s2               # Return max run length in $v0
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address
    addiu   $sp, $sp, 24           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop