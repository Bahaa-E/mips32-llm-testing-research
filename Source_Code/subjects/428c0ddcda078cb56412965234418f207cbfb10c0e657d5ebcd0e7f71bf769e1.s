probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save x (a0) for potential restoration

    move    $t0, $a0               # t0 = x
    move    $t1, $a1               # t1 = lo
    move    $t2, $a2               # t2 = hi

    # Check if x < lo
    slt     $t3, $t0, $t1          # t3 = (x < lo) ? 1 : 0
    beqz    $t3, p_check_hi        # If x >= lo, check hi
    nop                            # Delay slot (nop)

    move    $v0, $t1               # x < lo, clamp to lo
    b       p_exit                 # Exit procedure
    nop                            # Delay slot (nop)

p_check_hi:
    # Check if x > hi
    slt     $t3, $t2, $t0          # t3 = (hi < x) ? 1 : 0
    beqz    $t3, p_return_x        # If x <= hi, return x
    nop                            # Delay slot (nop)

    move    $v0, $t2               # x > hi, clamp to hi
    b       p_exit                 # Exit procedure
    nop                            # Delay slot (nop)

p_return_x:
    move    $v0, $t0               # x is within [lo, hi], return x
    b       p_exit                 # Exit procedure
    nop                            # Delay slot (nop)

p_exit:
    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore x (a0)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                            # Delay slot (nop)