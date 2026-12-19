probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save x (a0) for potential restoration

    move    $t0, $a0               # t0 = x
    move    $t1, $a1               # t1 = lo
    move    $t2, $a2               # t2 = hi

    # Clamp x to [lo, hi]
    blt     $t0, $t1, p_clamp_lo   # If x < lo, branch to clamp to lo
    nop

    bgt     $t0, $t2, p_clamp_hi   # If x > hi, branch to clamp to hi
    nop

    # x is already within [lo, hi], return x
    move    $v0, $t0               # v0 = x
    j       p_exit                 # Jump to exit
    nop

p_clamp_lo:
    move    $v0, $t1               # v0 = lo
    j       p_exit                 # Jump to exit
    nop

p_clamp_hi:
    move    $v0, $t2               # v0 = hi
    j       p_exit                 # Jump to exit
    nop

p_exit:
    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore x (a0)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop