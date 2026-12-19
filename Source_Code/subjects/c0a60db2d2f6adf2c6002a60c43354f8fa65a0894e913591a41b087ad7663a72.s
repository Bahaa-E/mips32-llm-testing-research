probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $s2, 0             # $s2 = running sum (initialized to 0)

p_loop:
    beqz    $s1, p_done        # If length is 0, go to done
    nop                        # Delay slot (nop)

    lw      $t0, 0($s0)        # Load current array element into $t0
    add     $s2, $s2, $t0      # Add element to running sum
    addiu   $s0, $s0, 4        # Move to next element
    addiu   $s1, $s1, -1       # Decrement length
    j       p_loop             # Repeat loop
    nop                        # Delay slot (nop)

p_done:
    move    $v0, $s2           # Move sum to $v0 (result)

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space

    jr      $ra                # Return to caller
    nop                        # Delay slot (nop)