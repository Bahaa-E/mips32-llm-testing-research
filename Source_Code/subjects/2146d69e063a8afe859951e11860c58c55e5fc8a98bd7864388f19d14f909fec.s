probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save argument

    # Load argument into $t0
    move    $t0, $a0

    # Handle the case where the argument is zero
    beqz    $t0, p_zero            # If $t0 is zero, jump to p_zero
    nop

    # Count trailing zeros
p_loop:
    andi    $t1, $t0, 1            # Check least significant bit
    bnez    $t1, p_done            # If bit is set, exit loop
    nop
    srl     $t0, $t0, 1            # Shift right by 1
    addi    $v0, $v0, 1            # Increment zero count
    j       p_loop                 # Repeat loop
    nop

p_done:
    j       p_exit                 # Jump to exit
    nop

p_zero:
    li      $v0, 32                # Return 32 for zero input

p_exit:
    # Restore saved registers and return
    lw      $a0, 8($sp)            # Restore argument (not strictly necessary but for completeness)
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop