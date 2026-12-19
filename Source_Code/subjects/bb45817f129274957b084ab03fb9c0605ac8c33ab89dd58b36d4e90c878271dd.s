probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)       # Save return address
    sw      $fp, 8($sp)        # Save frame pointer
    move    $fp, $sp           # Set frame pointer to current stack pointer

    move    $t0, $a0           # $t0 = base address of array
    move    $t1, $a1           # $t1 = length of array
    li      $v0, 0             # Initialize sum to 0

p_loop:
    beqz    $t1, p_end         # If length is 0, exit loop
    nop                        # Delay slot (educational nop)

    lw      $t2, 0($t0)        # Load current element into $t2
    add     $v0, $v0, $t2      # Add current element to sum
    addiu   $t0, $t0, 4        # Move to next element
    addiu   $t1, $t1, -1       # Decrement length
    j       p_loop             # Repeat loop
    nop                        # Delay slot (educational nop)

p_end:
    move    $sp, $fp           # Restore stack pointer
    lw      $fp, 8($sp)        # Restore frame pointer
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop                        # Delay slot (educational nop)