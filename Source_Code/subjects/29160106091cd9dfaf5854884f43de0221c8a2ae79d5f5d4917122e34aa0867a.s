probe:
    # Save caller-saved registers and maintain stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save $a0 (x)
    sw      $a1, 4($sp)            # Save $a1 (k)

    # Load arguments into working registers
    lw      $t0, 8($sp)            # $t0 = x
    lw      $t1, 4($sp)            # $t1 = k

    # Perform the left rotation
    sll     $t2, $t0, $t1          # Rotate x left by k bits
    srl     $t3, $t0, 32-$t1       # Shift out the bits that wrapped around
    or      $v0, $t2, $t3          # Combine the two parts

    # Restore saved registers and return
    lw      $a1, 4($sp)            # Restore $a1 (not strictly necessary but for clarity)
    lw      $a0, 8($sp)            # Restore $a0 (not strictly necessary but for clarity)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    nop                            # Explicit nop after stack deallocation
    jr      $ra                    # Return to caller
    nop                            # Explicit nop after control transfer