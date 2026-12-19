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

    # Check if length is less than 2
    slti $t0, $a1, 2
    beqz $t0, p_outer_loop
    j p_restore

p_outer_loop:
    # Outer loop index i
    move $s1, $zero  # $s1 = i

p_inner_loop:
    # Inner loop index j
    addi $s2, $s1, 1  # $s2 = j

    # Check if j < length
    bge $s2, $a1, p_outer_loop_next

    # Load a[i] and a[j]
    sll $t0, $s1, 2
    add $t0, $a0, $t0
    lw $s3, 0($t0)  # $s3 = a[i]

    sll $t1, $s2, 2
    add $t1, $a0, $t1
    lw $s4, 0($t1)  # $s4 = a[j]

    # Calculate diff = a[j] - a[i]
    sub $t2, $s4, $s3  # $t2 = diff

    # Check if diff > max_diff
    blt $t2, $s0, p_inner_loop_next

    # Update max_diff
    move $s0, $t2

p_inner_loop_next:
    # Increment j
    addi $s2, $s2, 1
    j p_inner_loop

p_outer_loop_next:
    # Increment i
    addi $s1, $s1, 1

    # Check if i < length - 1
    blt $s1, $a1, p_inner_loop
    j p_restore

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