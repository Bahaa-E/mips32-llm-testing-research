probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $fp, 8($sp)            # Save frame pointer
    move    $fp, $sp               # Set frame pointer to current stack pointer
    move    $s0, $a0               # Save base address in $s0
    move    $s1, $a1               # Save length in $s1
    li      $v0, 0                 # Initialize sum to 0

p_loop:
    beqz    $s1, p_end             # If length is 0, exit loop
    nop                           # Delay slot (not strictly needed but added for clarity)

    lw      $a0, 0($s0)            # Load current array element into $a0
    jal     positive               # Call positive function
    nop                           # Delay slot (not strictly needed but added for clarity)

    move    $t0, $v0               # Move result of positive into $t0
    bgez    $t0, p_add             # If result is non-negative, add to sum
    nop                           # Delay slot (not strictly needed but added for clarity)
    li      $t0, 0                 # Otherwise, set $t0 to 0

p_add:
    addu    $v0, $v0, $t0          # Add $t0 to sum
    addiu   $s0, $s0, 4            # Move to next array element
    addiu   $s1, $s1, -1           # Decrement length
    j       p_loop                 # Repeat loop
    nop                           # Delay slot (not strictly needed but added for clarity)

p_end:
    move    $sp, $fp               # Restore stack pointer
    lw      $fp, 8($sp)            # Restore frame pointer
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                           # Delay slot (not strictly needed but added for clarity)