probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save x (a0) for potential restoration

    move    $v0, $a0               # Assume x is the result initially
    blt     $v0, $a1, p_clamp_lo   # If x < lo, clamp to lo
    bgt     $v0, $a2, p_clamp_hi   # If x > hi, clamp to hi
    j       p_exit                 # x is within [lo, hi], no clamping needed

p_clamp_lo:
    move    $v0, $a1               # Clamp to lo
    j       p_exit                 # Jump to exit

p_clamp_hi:
    move    $v0, $a2               # Clamp to hi
    j       p_exit                 # Jump to exit

p_exit:
    # Restore registers and return
    lw      $ra, 12($sp)           # Restore return address
    lw      $a0, 8($sp)            # Restore x (a0)
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                            # Explicit NOP after jr