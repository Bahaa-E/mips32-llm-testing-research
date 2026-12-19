.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save argument x

    # Load argument x into $t0
    lw      $t0, 8($sp)

    # Handle x = 0 case
    li      $v0, 1                 # Assume 1 digit for x = 0
    beqz    $t0, p_done            # If x is 0, skip to done
    nop

    # Determine sign and work with absolute value
    slt     $t1, $t0, $zero        # Check if x < 0
    movn    $t0, $t0, $t1          # If x < 0, negate x (abs(x))

    # Count digits
    li      $v0, 0                 # Initialize digit count to 0
p_loop:
    beqz    $t0, p_done            # If t0 is 0, exit loop
    nop
    addiu   $v0, $v0, 1            # Increment digit count
    divu    $t0, $t0, 10           # Divide t0 by 10
    mfhi    $t0                    # Get remainder (not used)
    mflo    $t0                    # Get quotient
    b       p_loop                 # Repeat loop
    nop

p_done:
    # Restore saved registers and return
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop