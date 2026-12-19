.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $a0, 8($sp)

    # Load argument x into $t0
    move $t0, $a0

    # Handle x == 0 case
    li $v0, 1          # Assume 1 digit for 0
    beqz $t0, p_done   # If x is 0, skip to done
    nop

    # Ensure $t0 is positive
    bltz $t0, p_negate # If x < 0, negate it
    nop

    # Count digits in abs(x)
p_count:
    li $v0, 0          # Initialize digit count to 0
p_loop:
    divu $t0, $t0, 10  # Divide by 10
    addi $v0, $v0, 1   # Increment digit count
    bnez $t0, p_loop   # Repeat until quotient is 0
    nop

p_done:
    # Restore registers and return
    lw $a0, 8($sp)
    lw $ra, 12($sp)
    addi $sp, $sp, 16
    jr $ra
    nop

p_negate:
    neg $t0, $t0       # Negate x
    j p_count          # Jump to digit counting loop
    nop