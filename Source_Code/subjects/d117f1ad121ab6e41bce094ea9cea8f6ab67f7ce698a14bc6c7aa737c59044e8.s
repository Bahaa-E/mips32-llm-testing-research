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
    sra     $t3, $t2, 31           # $t3 = sign bit of $t2 (0 or -1)
    xor     $t4, $t2, $t3          # $t4 = $t2 ^ $t3 (flip bits if negative)
    subu    $v0, $t4, $t3          # $v0 = |x - y| (absolute difference)

    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore $a0
    lw      $a1, 4($sp)            # Restore $a1
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    nop                            # Explicit NOP after stack deallocation
    jr      $ra                    # Return to caller
    nop                            # Explicit NOP after control transfer