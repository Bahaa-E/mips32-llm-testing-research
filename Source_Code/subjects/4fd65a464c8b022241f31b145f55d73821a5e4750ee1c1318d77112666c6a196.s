probe:
    addiu   $sp, $sp, -16      # Allocate stack space (16 bytes)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address
    move    $s1, $a1           # $s1 = length
    li      $s2, 0             # $s2 = max run length
    li      $t0, 0             # $t0 = current run length
    li      $t1, -1            # $t1 = previous element (init to invalid)

p_loop:
    beqz    $s1, p_end         # If length is 0, end loop
    nop

    lw      $t2, 0($s0)        # Load current element
    beq     $s1, 1, p_single   # If only one element left, handle separately
    nop

    bgt     $t2, $t1, p_inc    # If current > previous, increment run
    nop
    move    $t0, $zero         # Otherwise, reset run length

p_inc:
    addi    $t0, $t0, 1        # Increment current run length
    bgt     $t0, $s2, p_update # If current run > max run, update max
    nop
    j       p_next             # Continue to next element
    nop

p_update:
    move    $s2, $t0           # Update max run length
    j       p_next             # Continue to next element
    nop

p_single:
    bnez    $t0, p_update_single # If single element and run was ongoing, update max
    nop
    j       p_end              # Otherwise, end loop
    nop

p_update_single:
    move    $s2, $t0           # Update max run length
    j       p_end              # End loop
    nop

p_next:
    addi    $s0, $s0, 4        # Move to next element
    addi    $s1, $s1, -1       # Decrement length
    move    $t1, $t2           # Update previous element
    j       p_loop             # Repeat loop
    nop

p_end:
    move    $v0, $s2           # Return max run length in $v0

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space

    jr      $ra                # Return to caller
    nop