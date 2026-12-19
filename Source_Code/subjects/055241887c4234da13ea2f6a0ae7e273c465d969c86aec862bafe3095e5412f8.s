probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save x (a0)

    # Load arguments into registers
    move    $t0, $a0               # x in $t0
    move    $t1, $a1               # lo in $t1
    move    $t2, $a2               # hi in $t2

    # Clamp x to [lo, hi]
    p_clamp_lo:
        bge    $t0, $t1, p_clamp_hi  # If x >= lo, check hi
        move   $t0, $t1             # Otherwise, x = lo
        nop

    p_clamp_hi:
        ble    $t0, $t2, p_clamp_end # If x <= hi, done
        move   $t0, $t2             # Otherwise, x = hi
        nop

    p_clamp_end:
        # Return clamped value in $v0
        move   $v0, $t0

    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore x (a0)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop