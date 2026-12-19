probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save argument x

    # Load argument x into $t0
    move    $t0, $a0

    # Handle special case for x = 0
    li      $v0, 1                 # Assume 1 digit for x = 0
    beqz    $t0, p_done            # If x is 0, skip to done
    nop

    # Ensure $t0 is positive (absolute value)
    bltz    $t0, p_negate          # If x < 0, negate it
    nop
    j       p_count                # Skip negation if x >= 0
    nop

p_negate:
    neg     $t0, $t0               # Negate x

p_count:
    li      $v0, 0                 # Initialize digit count to 0

p_loop:
    divu    $t0, $t0, 10           # Divide by 10
    mfhi    $t1                    # Get remainder (not used directly)
    addi    $v0, $v0, 1            # Increment digit count
    bnez    $t0, p_loop            # Repeat if quotient is not zero
    nop

p_done:
    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore argument x (not strictly necessary)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop