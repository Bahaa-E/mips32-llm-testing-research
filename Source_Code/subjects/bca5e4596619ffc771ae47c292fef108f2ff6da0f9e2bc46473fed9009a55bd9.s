probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save $a0 (x)
    sw      $a1, 4($sp)            # Save $a1 (y)

    # Load arguments into registers
    lw      $t0, 8($sp)            # $t0 = x
    lw      $t1, 4($sp)            # $t1 = y

    # Perform addition and check for carry
    addu    $t2, $t0, $t1          # $t2 = x + y
    sltu    $v0, $t2, $t0          # $v0 = 1 if carry, else 0 (carry out if sum < x)

    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore $a0
    lw      $a1, 4($sp)            # Restore $a1
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                            # Explicit nop after control transfer