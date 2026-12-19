probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    sw      $s1, 4($sp)            # Save $s1
    sw      $s2, 0($sp)            # Save $s2

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $s2, 0                 # $s2 = sum (initialized to 0)

p_loop:
    beqz    $s1, p_end             # If length is 0, exit loop
    nop

    lw      $a0, 0($s0)            # Load current array element into $a0
    jal     positive               # Call positive function
    nop
    move    $a0, $v0               # Move result of positive back to $a0 (max(0, item))
    addu    $s2, $s2, $v0          # Add result to sum ($s2)

    addiu   $s0, $s0, 4            # Move to next array element
    addiu   $s1, $s1, -1           # Decrement length
    j       p_loop                 # Repeat loop
    nop

p_end:
    move    $v0, $s2               # Move sum to return value ($v0)

    lw      $s2, 0($sp)            # Restore $s2
    lw      $s1, 4($sp)            # Restore $s1
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    jr      $ra                    # Return to caller
    nop