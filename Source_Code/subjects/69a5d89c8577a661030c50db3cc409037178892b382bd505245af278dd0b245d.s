probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    move    $s0, $a0           # Copy argument x to $s0

    li      $v0, 0             # Initialize result to 0
    li      $t0, 32            # Loop counter for 32 bits

p_loop:
    beqz    $t0, p_done        # If counter is 0, exit loop
    nop                        # Delay slot (educational)

    andi    $t1, $s0, 1        # Extract LSB of x
    sll     $v0, $v0, 1        # Shift result left by 1
    or      $v0, $v0, $t1      # Insert LSB into result
    srl     $s0, $s0, 1        # Shift x right by 1
    addi    $t0, $t0, -1       # Decrement loop counter
    j       p_loop             # Repeat loop
    nop                        # Delay slot (educational)

p_done:
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop                        # Delay slot (educational)