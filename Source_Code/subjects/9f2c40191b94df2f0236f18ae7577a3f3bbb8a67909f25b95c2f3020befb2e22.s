probe:
    # Save caller-saved registers and maintain stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 0($sp)            # Save return address
    sw      $s0, 4($sp)            # Save $s0 (will be used as loop counter)

    move    $s0, $a2               # Copy array length to $s0 (loop counter)
    li      $v0, 0                 # Initialize result count to 0

p_loop:
    beqz    $s0, p_end             # If length is 0, exit loop
    nop                            # Delay slot (nop after branch)

    lw      $t0, 0($a0)            # Load word from first array
    lw      $t1, 0($a1)            # Load word from second array
    beq     $t0, $t1, p_equal      # If words are equal, increment count
    nop                            # Delay slot (nop after branch)

    j       p_next                # Words not equal, proceed to next iteration
    nop                            # Delay slot (nop after jump)

p_equal:
    addiu   $v0, $v0, 1            # Increment equal count

p_next:
    addiu   $a0, $a0, 4            # Move to next word in first array
    addiu   $a1, $a1, 4            # Move to next word in second array
    addiu   $s0, $s0, -1           # Decrement loop counter
    j       p_loop                 # Repeat loop
    nop                            # Delay slot (nop after jump)

p_end:
    # Restore saved registers and return
    lw      $ra, 0($sp)            # Restore return address
    lw      $s0, 4($sp)            # Restore $s0
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                            # Delay slot (nop after jump)