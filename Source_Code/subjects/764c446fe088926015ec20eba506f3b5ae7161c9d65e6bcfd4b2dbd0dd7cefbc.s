probe:
    # Save caller-saved registers and maintain stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on the stack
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
    subu    $t5, $t4, $t0          # Calculate remainder (digit)
    add     $t5, $t5, $t5          # Adjust remainder to correct digit
    subu    $t5, $t0, $t5          # Extract the last digit
    nop

    bnez    $t3, p_subtract        # If counter is odd, subtract
    nop
    add     $t1, $t1, $t5          # Otherwise, add the digit
    j       p_next                 # Continue to next iteration
    nop

p_subtract:
    sub     $t1, $t1, $t5          # Subtract the digit

p_next:
    addi    $t3, $t3, 1            # Increment counter
    sll     $t2, $t2, 1            # Toggle sign flag (1 -> 2 -> 4 -> ...)
    srl     $t2, $t2, 1            # (2 -> 1 -> 2 -> ...)
    div     $t0, $t0, 10           # Remove the last digit
    mflo    $t0                    # Get quotient
    j       p_loop                 # Repeat loop
    nop

p_done:
    move    $v0, $t1               # Move result to $v0

    # Restore saved registers and deallocate stack
    lw      $a0, 8($sp)            # Restore argument x
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    jr      $ra                    # Return to caller
    nop

p_negate:
    neg     $t0, $t0               # Negate x
    j       p_loop                 # Start loop
    nop