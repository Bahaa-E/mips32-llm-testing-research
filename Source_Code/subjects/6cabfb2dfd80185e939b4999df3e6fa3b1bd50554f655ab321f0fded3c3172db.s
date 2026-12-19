.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $a0, 8($sp)

    # Load argument x into $t0
    move $t0, $a0

    # Handle special case for x = 0
    beqz $t0, p_zero
    nop

p_count:
    # Initialize digit count to 0
    li $v0, 0

p_loop:
    # Make x positive for counting
    bltz $t0, p_negate
    nop

    # Divide x by 10
    div $t0, $t0, 10

    # Increment digit count
    addi $v0, $v0, 1

    # Check if x is 0
    bnez $t0, p_loop
    nop

    j p_end
    nop

p_zero:
    # Set digit count to 1 for x = 0
    li $v0, 1
    j p_end
    nop

p_negate:
    # Negate x for negative inputs
    neg $t0, $t0
    j p_loop
    nop

p_end:
    # Restore caller-saved registers and return
    lw $a0, 8($sp)
    lw $ra, 12($sp)
    addi $sp, $sp, 16
    jr $ra
    nop