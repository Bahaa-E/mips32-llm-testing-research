probe:
    # Save registers
    addi $sp, $sp, -24
    sw $s0, 0($sp)
    sw $s1, 4($sp)
    sw $s2, 8($sp)
    sw $s3, 12($sp)
    sw $s4, 16($sp)
    sw $ra, 20($sp)

    # Initialize max_diff to 0
    li $v0, 0
    move $s0, $v0  # $s0 = max_diff

    # Check if array length is less than 2
    slti $t0, $a1, 2
    beqz $t0, p_outer_loop
    j p_restore

p_outer_loop:
    # Outer loop: i from 0 to length-2
    move $s1, $a0  # $s1 = base address
    li $s2, 0      # $s2 = i

p_outer_loop_start:
    slt $t0, $s2, $a1
    beqz $t0, p_restore

    # Inner loop: j from i+1 to length-1
    addi $s3, $s2, 1  # $s3 = j

p_inner_loop_start:
    slt $t0, $s3, $a1
    beqz $t0, p_outer_loop_next

    # Load a[i] and a[j]
    sll $t1, $s2, 2
    add $t1, $s1, $t1
    lw $s4, 0($t1)  # $s4 = a[i]

    sll $t1, $s3, 2
    add $t1, $s1, $t1
    lw $s5, 0($t1)  # $s5 = a[j]

    # Calculate diff = a[j] - a[i]
    sub $s6, $s5, $s4  # $s6 = diff

    # Check if diff > max_diff
    slt $t0, $s0, $s6
    beqz $t0, p_inner_loop_next
    move $s0, $s6  # Update max_diff

p_inner_loop_next:
    addi $s3, $s3, 1
    j p_inner_loop_start

p_outer_loop_next:
    addi $s2, $s2, 1
    j p_outer_loop_start

p_restore:
    # Restore max_diff to $v0
    move $v0, $s0

    # Restore registers
    lw $s0, 0($sp)
    lw $s1, 4($sp)
    lw $s2, 8($sp)
    lw $s3, 12($sp)
    lw $s4, 16($sp)
    lw $ra, 20($sp)
    addi $sp, $sp, 24

    # Return
    jr $ra
    nop