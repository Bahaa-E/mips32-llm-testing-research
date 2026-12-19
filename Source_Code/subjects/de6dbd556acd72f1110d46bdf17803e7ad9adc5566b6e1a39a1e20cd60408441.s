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
    li $s2, -1000         # $s2 = min_val (initialized to -1000)
    li $s3, -1000         # $s3 = max_val (initialized to -1000)
    li $s4, 0             # $s4 = max_diff (initialized to 0)

    # Handle edge case where length <= 1
    beq $s1, $zero, p_done

    # Outer loop: i from 0 to length-1
p_outer_loop:
    lw $s5, 0($s0)        # $s5 = a[i]
    bge $s5, $s2, p_update_min
    move $s2, $s5         # Update min_val if a[i] < min_val

p_update_min:
    bge $s5, $s3, p_next_i
    move $s3, $s5         # Update max_val if a[i] < max_val (to handle negative differences)

p_next_i:
    addi $s0, $s0, 4      # Move to next element
    addi $s1, $s1, -1     # Decrement length
    bnez $s1, p_outer_loop
    nop

p_reset:
    move $s0, $a0         # Reset base address
    move $a1, $s1         # Restore original length
    li $t0, 0             # $t0 = i (outer loop index)
    li $t1, 1             # $t1 = j (inner loop index)

p_inner_loop:
    bge $t1, $a1, p_done  # If j >= length, exit
    lw $t2, 0($s0)        # $t2 = a[i]
    lw $t3, 4($s0)        # $t3 = a[j]
    sub $t4, $t3, $t2     # $t4 = a[j] - a[i]
    bltz $t4, p_next_j    # If a[j] - a[i] < 0, skip
    bgt $t4, $s4, p_update_max
    j p_next_j
    nop

p_update_max:
    move $s4, $t4         # Update max_diff if a[j] - a[i] > max_diff

p_next_j:
    addi $s0, $s0, 4      # Move to next element
    addi $t1, $t1, 1      # Increment j
    j p_inner_loop
    nop

p_done:
    move $v0, $s4         # Return max_diff in $v0

    # Restore registers
    lw $s0, 0($sp)
    lw $s1, 4($sp)
    lw $s2, 8($sp)
    lw $s3, 12($sp)
    lw $s4, 16($sp)
    lw $ra, 20($sp)
    addi $sp, $sp, 24

    jr $ra
    nop