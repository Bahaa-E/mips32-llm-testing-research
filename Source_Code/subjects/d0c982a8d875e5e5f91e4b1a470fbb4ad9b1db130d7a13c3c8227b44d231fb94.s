probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    move    $s0, $a0           # Copy argument to $s0
    li      $v0, 0             # Initialize result to 0

p_loop:
    andi    $t0, $s0, 1        # Check least significant bit
    add     $v0, $v0, $t0      # Add bit to result
    srl     $s0, $s0, 1        # Shift right by 1
    bnez    $s0, p_loop        # Repeat if not zero
    nop                        # Delay slot (explicit nop)

    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop                        # Delay slot (explicit nop)