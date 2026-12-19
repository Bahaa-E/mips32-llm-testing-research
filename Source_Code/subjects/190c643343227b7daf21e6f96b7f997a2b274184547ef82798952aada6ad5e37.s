probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save x (a0)

    # Load arguments into registers
    move    $t0, $a0               # x in t0
    move    $t1, $a1               # lo in t1
    move    $t2, $a2               # hi in t2

    # Compare x with lo and clamp if necessary
    blt     $t0, $t1, p_clamp_lo    # If x < lo, clamp to lo
    nop

    # Compare x with hi and clamp if necessary
    bgt     $t0, $t2, p_clamp_hi    # If x > hi, clamp to hi
    nop

    # If lo <= x <= hi, return x
    move    $v0, $t0               # Return x in v0
    j       p_exit                 # Jump to exit
    nop

p_clamp_lo:
    move    $v0, $t1               # Clamp to lo
    j       p_exit                 # Jump to exit
    nop

p_clamp_hi:
    move    $v0, $t2               # Clamp to hi
    j       p_exit                 # Jump to exit
    nop

p_exit:
    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore x (a0)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop