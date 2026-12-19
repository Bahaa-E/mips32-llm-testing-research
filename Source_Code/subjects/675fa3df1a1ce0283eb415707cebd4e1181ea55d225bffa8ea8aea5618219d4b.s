.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $a0, 8($sp)

    # Load argument x into $t0
    move $t0, $a0

    # Handle x = 0 case
    li $v0, 1          # Assume 1 digit for x = 0
    beqz $t0, p_done   # Branch if x is 0
    nop

    # Prepare for counting digits
    move $t1, $t0      # Copy x to $t1
    bltz $t1, p_abs    # If x < 0, make it positive
    nop

    # Count digits
p_count:
    div $t1, $t1, 10   # Divide by 10
    addi $v0, $v0, 1   # Increment digit count
    bnez $t1, p_count  # Repeat if not zero
    nop

    j p_done           # Exit loop
    nop

p_abs:
    neg $t1, $t1       # Make x positive
    j p_count          # Start counting
    nop

p_done:
    # Restore registers and return
    lw $a0, 8($sp)
    lw $ra, 12($sp)
    addi $sp, $sp, 16
    jr $ra             # Return
    nop