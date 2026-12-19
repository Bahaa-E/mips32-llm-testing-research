probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save $a0 (x)
    sw      $a1, 4($sp)            # Save $a1 (y)

    # Load arguments into working registers
    lw      $t0, 8($sp)            # $t0 = x
    lw      $t1, 4($sp)            # $t1 = y

    # Compute signed difference (x - y)
    sub     $t2, $t0, $t1          # $t2 = x - y (signed difference)

    # Compute absolute value of the difference
    bltz    $t2, p_neg_diff        # If $t2 < 0, branch to p_neg_diff
    nop
    j       p_abs_done             # Otherwise, difference is already non-negative
    nop

p_neg_diff:
    subu    $t2, $zero, $t2        # $t2 = -($t2) (absolute value)
    nop

p_abs_done:
    # Move result to $v0
    move    $v0, $t2               # $v0 = absolute difference

    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore $a0
    lw      $a1, 4($sp)            # Restore $a1
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop