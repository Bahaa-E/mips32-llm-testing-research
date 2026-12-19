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

    andi    $t4, $t0, 0xf          # Extract last digit
    mul     $t4, $t4, $t2          # Apply sign to digit
    add     $t1, $t1, $t4          # Accumulate sum

    sll     $t2, $t2, 1            # Toggle sign flag (1 -> 2 -> 4 -> ...)
    srl     $t0, $t0, 4            # Shift x right by 4 bits (remove last digit)
    addi    $t3, $t3, 1            # Increment loop counter
    j       p_loop                 # Repeat loop
    nop

p_negate:
    neg     $t0, $t0               # Negate x
    j       p_abs                  # Continue with absolute value
    nop

p_done:
    move    $v0, $t1               # Move result to $v0

    # Restore saved registers and deallocate stack
    lw      $a0, 8($sp)            # Restore argument x
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    jr      $ra                    # Return to caller
    nop