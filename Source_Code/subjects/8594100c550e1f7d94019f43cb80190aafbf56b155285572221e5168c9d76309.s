probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = array1 base pointer
    move    $s1, $a1           # $s1 = array2 base pointer
    move    $s2, $a2           # $s2 = length
    li      $v0, 0             # Initialize result counter to 0

p_loop:
    beqz    $s2, p_end         # If length is 0, exit loop
    nop                        # Delay slot (not needed here, but explicit)

    lw      $t0, 0($s0)        # Load word from array1
    lw      $t1, 0($s1)        # Load word from array2
    beq     $t0, $t1, p_equal  # If words are equal, increment counter
    nop                        # Delay slot (not needed here, but explicit)

    j       p_next             # Words not equal, skip increment
    nop                        # Delay slot (not needed here, but explicit)

p_equal:
    addiu   $v0, $v0, 1        # Increment counter

p_next:
    addiu   $s0, $s0, 4        # Move to next element in array1
    addiu   $s1, $s1, 4        # Move to next element in array2
    addiu   $s2, $s2, -1       # Decrement length
    j       p_loop             # Repeat loop
    nop                        # Delay slot (not needed here, but explicit)

p_end:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop                        # Delay slot (not needed here, but explicit)