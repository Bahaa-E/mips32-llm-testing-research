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

    # Calculate a[i] - a[j]
    sll $t0, $s1, 2          # $t0 = i * 4
    sll $t1, $s2, 2          # $t1 = j * 4
    add $t2, $a0, $t0        # $t2 = base + i * 4
    add $t3, $a0, $t1        # $t3 = base + j * 4
    lw $t4, 0($t2)           # $t4 = a[i]
    lw $t5, 0($t3)           # $t5 = a[j]
    sub $t6, $t4, $t5        # $t6 = a[i] - a[j]

    # Check if difference is positive and greater than max_diff
    bltz $t6, p_inner_loop_next
    bgt $s0, $t6, p_inner_loop_next

    # Update max_diff
    move $s0, $t6

p_inner_loop_next:
    addi $s2, $s2, 1         # j++
    blt $s2, $a1, p_inner_loop
    nop

p_outer_loop_next:
    addi $s1, $s1, 1         # i++
    blt $s1, $a1, p_outer_loop
    nop

p_restore:
    # Restore registers
    lw $s0, 0($sp)
    lw $s1, 4($sp)
    lw $s2, 8($sp)
    lw $s3, 12($sp)
    lw $s4, 16($sp)
    lw $ra, 20($sp)
    addi $sp, $sp, 24

    # Return max_diff in $v0
    move $v0, $s0
    jr $ra
    nop