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

    mul     $t4, $t0, 10           # Multiply x by 10
    mflo    $t4                    # Get result in $t4
    subu    $t5, $t4, $t0          # Calculate 10x - x to get digit
    srl     $t5, $t5, 1            # Right shift to get last digit
    add     $t1, $t1, $t5          # Add digit to sum
    subu    $t1, $t1, $t2          # Apply sign (subtract if sign flag is -1)
    neg     $t2, $t2               # Toggle sign flag
    sll     $t2, $t2, 1            # Convert to 1 or -1
    addiu   $t3, $t3, 1            # Increment loop counter

    div     $t0, 10                # Divide x by 10
    mflo    $t0                    # Get quotient in $t0
    b       p_loop                 # Repeat loop
    nop

p_negate:
    neg     $t0, $t0               # Negate x
    b       p_abs                  # Continue with absolute value
    nop

p_done:
    move    $v0, $t1               # Move result to $v0

    # Restore saved registers and deallocate stack
    lw      $a0, 8($sp)            # Restore argument x
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    jr      $ra                    # Return to caller
    nop