probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $fp, 8($sp)            # Save frame pointer
    move    $fp, $sp               # Set frame pointer to current stack pointer
    li      $v0, 0                 # Initialize sum to 0

p_loop:
    beqz    $a1, p_end             # If length is 0, exit loop
    nop                            # Delay slot (educational pseudo-instruction)

    sll     $t0, $a1, 2            # Calculate offset: length * 4
    add     $t0, $a0, $t0          # Calculate address of last element
    lw      $t1, 0($a0)            # Load current element into $t1
    move    $a0, $t1               # Move element to $a0 for positive call
    jal     positive               # Call positive procedure
    move    $t1, $v0               # Move result of positive back to $t1
    add     $v0, $v0, $t1          # Accumulate sum (modulo 2^32 inherent in add)
    addiu   $a0, $a0, 4            # Move to next element
    addi    $a1, $a1, -1           # Decrement length
    j       p_loop                 # Repeat loop
    nop                            # Delay slot (educational pseudo-instruction)

p_end:
    move    $sp, $fp               # Restore stack pointer
    lw      $fp, 8($sp)            # Restore frame pointer
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                            # Delay slot (educational pseudo-instruction)