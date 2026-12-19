probe:
    # Save caller-saved registers and set up stack alignment
    addiu   $sp, $sp, -24
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)
    sw      $s3, 0($sp)

    # Initialize variables
    li      $s0, 0          # $s0 = max_length (result)
    li      $s1, 0          # $s1 = current_length
    move    $s2, $a0        # $s2 = base address
    move    $s3, $a1        # $s3 = length

    # Handle edge case: empty array
    beqz    $s3, p_done     # if length == 0, return 0
    nop

p_loop:
    # Check if we've reached the end of the array
    slti    $t0, $s3, 1     # if length < 1, exit loop
    bnez    $t0, p_done
    nop

    # Load current and next elements
    sll     $t1, $s3, 2     # $t1 = offset = length * 4
    subu    $t1, $t1, 4     # $t1 = offset - 4
    addu    $t1, $s2, $t1   # $t1 = address of current element
    lw      $t2, 0($t1)     # $t2 = current element

    subi    $t3, $s3, 1     # $t3 = next index
    sll     $t3, $t3, 2     # $t3 = offset = (length - 1) * 4
    addu    $t3, $s2, $t3   # $t3 = address of next element
    lw      $t4, 0($t3)     # $t4 = next element

    # Compare current and next elements
    bne     $t2, $t4, p_update
    nop

    # If equal, increment current_length
    addi    $s1, $s1, 1

    # Update max_length if necessary
    bgtu    $s1, $s0, p_update_max
    nop
    j       p_next
    nop

p_update_max:
    move    $s0, $s1

p_next:
    # Move to the next element
    subi    $s3, $s3, 1
    j       p_loop
    nop

p_update:
    # Update max_length if necessary
    bgtu    $s1, $s0, p_update_max_end
    nop
    move    $s0, $s1

p_update_max_end:
    # Reset current_length
    li      $s1, 0

    # Move to the next element
    subi    $s3, $s3, 1
    j       p_loop
    nop

p_done:
    # Restore registers and return
    move    $v0, $s0        # return result in $v0
    lw      $s3, 0($sp)
    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $ra, 16($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop