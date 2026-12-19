probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address
    move    $s1, $a1           # $s1 = length
    li      $s2, 0             # $s2 = max run length
    li      $t0, 0             # $t0 = current run length

p_loop:
    beqz    $s1, p_end         # If length is 0, end
    nop

    lw      $t1, 0($s0)        # $t1 = current element
    addiu   $s0, $s0, 4        # Move to next element
    addi    $s1, $s1, -1       # Decrement length

    beqz    $t0, p_start_run   # If first element or after a non-increasing pair, start new run
    nop

    slt     $t2, $t1, $t3      # Check if current < previous
    bnez    $t2, p_reset_run   # If not increasing, reset run
    nop

    addi    $t0, $t0, 1        # Increment current run length
    j       p_update_max       # Update max run length
    nop

p_start_run:
    move    $t0, 1             # Start new run with length 1
    move    $t3, $t1           # Update previous element

p_update_max:
    slt     $t2, $s2, $t0      # Check if max < current run
    movn    $s2, $t0, $t2      # Update max if necessary
    j       p_loop             # Continue loop
    nop

p_reset_run:
    move    $t0, 0             # Reset current run length
    j       p_loop             # Continue loop
    nop

p_end:
    move    $v0, $s2           # Return max run length

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space

    jr      $ra                # Return
    nop