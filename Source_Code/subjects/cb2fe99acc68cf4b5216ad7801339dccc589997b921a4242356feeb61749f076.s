probe:
    # Save registers
    addi $sp, $sp, -24
    sw $s0, 0($sp)
    sw $s1, 4($sp)
    sw $s2, 8($sp)
    sw $s3, 12($sp)
    sw $s4, 16($sp)
    sw $ra, 20($sp)

    # Initialize min_start, max_end, and result
    move $s0, $a0         # $s0 = base address of array
    move $s1, $a1         # $s1 = length of array
    li $s2, -1000         # $s2 = min_start (initialized to a very small value)
    li $s3, -1000         # $s3 = max_end (initialized to a very small value)
    li $v0, 0             # $v0 = result (initialized to 0)

    # Handle edge case where length is 0 or 1
    beqz $s1, p_done      # if length is 0, go to done
    li $t0, 1
    bne $s1, $t0, p_loop  # if length is 1, go to done
    j p_done

p_loop:
    # Load a[i] into $t0
    li $t1, 0             # $t1 = i (outer loop index)
p_outer_loop:
    bge $t1, $s1, p_done  # if i >= length, go to done
    sll $t2, $t1, 2       # $t2 = i * 4
    add $t3, $s0, $t2     # $t3 = address of a[i]
    lw $t0, 0($t3)        # $t0 = a[i]

    # Inner loop: find max(a[j] - a[i]) for j > i
    li $t4, 0             # $t4 = j (inner loop index)
    addi $t4, $t1, 1      # start j from i+1
p_inner_loop:
    bge $t4, $s1, p_outer_next  # if j >= length, go to next i
    sll $t5, $t4, 2       # $t5 = j * 4
    add $t6, $s0, $t5     # $t6 = address of a[j]
    lw $t7, 0($t6)        # $t7 = a[j]

    sub $t8, $t7, $t0     # $t8 = a[j] - a[i]
    bltz $t8, p_inner_next # if a[j] - a[i] < 0, skip
    bgt $t8, $v0, p_update_result # if a[j] - a[i] > current result, update result
    j p_inner_next

p_update_result:
    move $v0, $t8         # update result
p_inner_next:
    addi $t4, $t4, 1      # increment j
    j p_inner_loop

p_outer_next:
    addi $t1, $t1, 1      # increment i
    j p_outer_loop

p_done:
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