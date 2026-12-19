probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on the stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    sw      $s1, 4($sp)            # Save $s1
    sw      $s2, 0($sp)            # Save $s2

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $v0, 0                 # Initialize result to 0 (default for empty array)
    li      $s2, 0                 # Initialize current run length to 0

p_loop:
    beqz    $s1, p_end             # If length is 0, end loop
    nop

    lw      $t0, 0($s0)            # Load current element
    addiu   $s0, $s0, 4            # Move to next element
    addi    $s1, $s1, -1           # Decrement remaining length

    beqz    $s2, p_init_run        # If no run has started, initialize
    nop

    slt     $t1, $t0, $t2          # Check if current element < previous element
    beqz    $t1, p_continue_run    # If not, continue run
    nop

    b       p_start_new_run        # Otherwise, start new run
    nop

p_init_run:
    move    $t2, $t0               # Set previous element to current
    li      $s2, 1                 # Start run length at 1
    j       p_loop                 # Continue loop
    nop

p_continue_run:
    addi    $s2, $s2, 1            # Increment run length
    slt     $t1, $v0, $s2          # Check if current run is longer than max
    bnez    $t1, p_update_max      # If yes, update max
    nop

    j       p_loop                 # Otherwise, continue loop
    nop

p_update_max:
    move    $v0, $s2               # Update max run length
    j       p_loop                 # Continue loop
    nop

p_start_new_run:
    move    $t2, $t0               # Set previous element to current
    li      $s2, 1                 # Reset run length to 1
    j       p_loop                 # Continue loop
    nop

p_end:
    lw      $s2, 0($sp)            # Restore $s2
    lw      $s1, 4($sp)            # Restore $s1
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop