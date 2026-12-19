probe:
    # Save caller-saved registers and maintain stack alignment
    addi $sp, $sp, -16
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)

    # Initialize counters
    li $s0, 0          # $s0 = index counter
    li $v0, 0          # $v0 = equal indices count
    move $s1, $a0      # $s1 = array1 base pointer
    move $s2, $a1      # $s2 = array2 base pointer
    move $s3, $a2      # $s3 = array length

p_loop:
    bge $s0, $s3, p_end # if index >= length, exit loop

    # Load elements from both arrays
    sll $t0, $s0, 2    # $t0 = index * 4 (word offset)
    lw $t1, 0($s1, $t0) # $t1 = array1[index]
    lw $t2, 0($s2, $t0) # $t2 = array2[index]

    beq $t1, $t2, p_equal # if array1[index] == array2[index], increment count
    j p_next

p_equal:
    addi $v0, $v0, 1   # increment equal indices count

p_next:
    addi $s0, $s0, 1   # increment index
    nop                # explicit nop after control transfer
    j p_loop

p_end:
    # Restore saved registers and return
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    addi $sp, $sp, 16
    jr $ra
    nop                # explicit nop after control transfer