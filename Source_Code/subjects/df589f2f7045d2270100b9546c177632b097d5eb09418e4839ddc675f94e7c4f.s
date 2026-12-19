probe:
    # Preserve $s0-$s7 on the stack
    addi $sp, $sp, -36
    sw $s0, 0($sp)
    sw $s1, 4($sp)
    sw $s2, 8($sp)
    sw $s3, 12($sp)
    sw $s4, 16($sp)
    sw $s5, 20($sp)
    sw $s6, 24($sp)
    sw $s7, 28($sp)
    sw $ra, 32($sp)

    # Initialize counter and index
    li $v0, 0
    li $t0, 0

p_loop:
    # Check if index == length
    beq $t0, $a2, p_done
    nop

    # Calculate offsets and load words
    sll $t1, $t0, 2
    add $t2, $a0, $t1
    add $t3, $a1, $t1
    lw $t4, 0($t2)
    lw $t5, 0($t3)

    # Compare elements
    bne $t4, $t5, p_next
    nop

    # Increment counter if equal
    addi $v0, $v0, 1

p_next:
    # Increment index and loop
    addi $t0, $t0, 1
    j p_loop
    nop

p_done:
    # Restore registers and return
    lw $s0, 0($sp)
    lw $s1, 4($sp)
    lw $s2, 8($sp)
    lw $s3, 12($sp)
    lw $s4, 16($sp)
    lw $s5, 20($sp)
    lw $s6, 24($sp)
    lw $s7, 28($sp)
    lw $ra, 32($sp)
    addi $sp, $sp, 36
    jr $ra
    nop