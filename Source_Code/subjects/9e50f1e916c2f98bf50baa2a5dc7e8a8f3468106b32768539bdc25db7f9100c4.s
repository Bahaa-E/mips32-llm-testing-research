probe:
    # Save registers
    addi $sp, $sp, -24
    sw $s0, 0($sp)
    sw $s1, 4($sp)
    sw $s2, 8($sp)
    sw $s3, 12($sp)
    sw $s4, 16($sp)
    sw $s5, 20($sp)

    # Initialize variables
    move $s0, $a0          # $s0 = base address
    move $s1, $a1          # $s1 = length
    li $s2, 0              # $s2 = max_run_length
    li $s3, 0              # $s3 = current_run_length
    li $s4, -1             # $s4 = previous_value (initialize to invalid value)

    # Handle edge case: length == 0
    beqz $s1, p_done

    # Iterate through the array
p_loop:
    lw $s5, 0($s0)         # $s5 = current value
    beq $s1, 1, p_last     # If last element, handle separately

    # Check if current value equals previous value
    bne $s5, $s4, p_reset_run
    addi $s3, $s3, 1       # Increment current run length
    b p_update_max

p_reset_run:
    move $s4, $s5          # Update previous value
    li $s3, 1              # Reset current run length to 1

p_update_max:
    bgt $s3, $s2, p_new_max
    j p_next

p_new_max:
    move $s2, $s3          # Update max run length

p_next:
    addi $s0, $s0, 4       # Move to next element
    addi $s1, $s1, -1      # Decrement length
    bnez $s1, p_loop       # Repeat if not done
    nop

p_last:
    # Handle last element separately
    bne $s5, $s4, p_done   # If different from previous, no change
    addi $s3, $s3, 1       # Increment current run length
    bgt $s3, $s2, p_last_max
    j p_done

p_last_max:
    move $s2, $s3          # Update max run length

p_done:
    # Restore registers
    lw $s0, 0($sp)
    lw $s1, 4($sp)
    lw $s2, 8($sp)
    lw $s3, 12($sp)
    lw $s4, 16($sp)
    lw $s5, 20($sp)
    addi $sp, $sp, 24

    # Return max run length in $v0
    move $v0, $s2
    jr $ra
    nop