.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $a0, 8($sp)

    # Load argument x into $t0
    move $t0, $a0

    # Handle special case for x = 0
    li $v0, 1          # Assume 1 digit for 0
    beqz $t0, p_return # Branch if x is 0
    nop

    # Determine if x is negative and take abs(x)
    slt $t1, $t0, $zero # $t1 = 1 if x < 0
    movn $t0, $t0, $t1  # $t0 = abs(x)

    # Count digits using log10 approximation
    li $t1, 0           # digit count initializer
p_count_loop:
    beq $t0, $zero, p_count_done # Exit loop if $t0 == 0
    nop
    li $t2, 10          # Load divisor
    div $t0, $t2        # $t0 = $t0 / 10
    mfhi $t3            # $t3 = remainder
    addi $t1, $t1, 1    # Increment digit count
    j p_count_loop      # Repeat
    nop
p_count_done:

    # Store result in $v0
    move $v0, $t1

    # Restore registers and return
p_return:
    lw $a0, 8($sp)
    lw $ra, 12($sp)
    addi $sp, $sp, 16
    jr $ra
    nop