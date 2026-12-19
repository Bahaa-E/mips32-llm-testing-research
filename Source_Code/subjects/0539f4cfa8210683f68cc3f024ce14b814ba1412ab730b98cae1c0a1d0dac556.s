probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    move    $s0, $a0               # $s0 = base address of array
    move    $t0, $a1               # $t0 = length of array
    li      $v0, 0                 # Initialize sum to 0

p_loop:
    beqz    $t0, p_end             # If length is 0, exit loop
    nop                            # Delay slot (not strictly needed here, but good practice)

    lw      $a0, 0($s0)            # Load current array element into $a0
    jal     magnitude              # Call magnitude function
    nop                            # Delay slot (not strictly needed here, but good practice)

    add     $v0, $v0, $v0          # Add magnitude to sum ($v0 += $v0, since $v0 already has the magnitude)
    addiu   $s0, $s0, 4            # Move to next array element
    addi    $t0, $t0, -1           # Decrement length
    j       p_loop                 # Repeat loop
    nop                            # Delay slot (not strictly needed here, but good practice)

p_end:
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                            # Delay slot (not strictly needed here, but good practice)