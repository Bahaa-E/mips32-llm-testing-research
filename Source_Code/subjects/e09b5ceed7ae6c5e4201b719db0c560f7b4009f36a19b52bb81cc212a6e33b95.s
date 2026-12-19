probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save argument x

    move    $t0, $a0               # Copy x to $t0
    li      $t1, 0                 # Initialize sum in $t1
    li      $t2, 1                 # Initialize sign flag (1 for positive)
    li      $t3, 0                 # Initialize loop counter

p_abs:
    bltz    $t0, p_negate          # If x < 0, negate it
    nop

p_loop:
    beqz    $t0, p_done            # If x == 0, exit loop
    nop

    move    $t4, $t0               # Save current x in $t4
    andi    $t5, $t4, 0xFF         # Extract last digit

    mul     $t5, $t5, $t2          # Apply sign to digit
    add     $t1, $t1, $t5          # Accumulate sum

    sll     $t2, $t2, 1            # Toggle sign for next digit (0: negative, nonzero: positive)
    srl     $t0, $t4, 0x1F         # Arithmetic right shift to preserve sign
    sra     $t0, $t0, 0x1E         # Shift right to remove last digit

    j       p_loop                 # Repeat loop
    nop

p_negate:
    neg     $t0, $t0               # Negate x
    j       p_abs                  # Continue with absolute value
    nop

p_done:
    move    $v0, $t1               # Move result to $v0

    # Restore registers and stack
    lw      $a0, 8($sp)            # Restore argument x
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    jr      $ra                    # Return to caller
    nop