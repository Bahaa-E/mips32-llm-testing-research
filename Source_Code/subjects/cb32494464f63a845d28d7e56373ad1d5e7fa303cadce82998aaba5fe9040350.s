probe:
    # Save registers
    addi $sp, $sp, -24
    sw $s0, 0($sp)
    sw $s1, 4($sp)
    sw $s2, 8($sp)
    sw $s3, 12($sp)
    sw $s4, 16($sp)
    sw $ra, 20($sp)

    # Initialize min_val and max_val
    move $s0, $a0         # $s0 = base address of array
    move $s1, $a1         # $s1 = length of array
    li $s2, -1000         # $s2 = min_val (initialize to -1000)
    li $s3, -1000         # $s3 = max_val (initialize to -1000)
    li $s4, 0             # $s4 = max_diff (initialize to 0)

    # Handle edge case: length <= 1
    beq $s1, $zero, p_done

    # Outer loop: i from 0 to length-1
p_outer_loop:
    lw $s5, 0($s0)        # $s5 = a[i]
    bge $s5, $s2, p_update_min
    move $s2, $s5         # Update min_val if a[i] < min_val

p_update_min:
    bge $s5, $s3, p_next_i
    move $s3, $s5         # Update max_val if a[i] < max_val (to handle negative differences)
    j p_next_i

p_update_max:
    move $s3, $s5         # Update max_val if a[i] > max_val

p_next_i:
    addi $s0, $s0, 4      # Move to next element
    addi $s1, $s1, -1     # Decrement length
    bnez $s1, p_outer_loop
    nop

p_done:
    # Calculate max_diff = max_val - min_val
    sub $s4, $s3, $s2     # $s4 = max_diff

    # Ensure max_diff is not negative
    bltz $s4, p_return_zero
    j p_return

p_return_zero:
    li $s4, 0             # Return 0 if all differences are negative

p_return:
    # Restore registers
    lw $s0, 0($sp)
    lw $s1, 4($sp)
    lw $s2, 8($sp)
    lw $s3, 12($sp)
    lw $s4, 16($sp)
    lw $ra, 20($sp)
    addi $sp, $sp, 24

    # Return max_diff in $v0
    move $v0, $s4
    jr $ra
    nop