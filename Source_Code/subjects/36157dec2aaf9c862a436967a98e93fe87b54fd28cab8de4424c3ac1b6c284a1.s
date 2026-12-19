probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $s2, 0             # $s2 = counter for opposite sign pairs
    li      $v0, 0             # Initialize result to 0

    beqz    $s1, p_done        # If length is 0, skip to done
    nop

    li      $t0, 1             # $t0 = index (starts at 1)

p_loop:
    slt     $t1, $t0, $s1      # Check if index < length
    beqz    $t1, p_done        # If index >= length, done
    nop

    sll     $t2, $t0, 2        # $t2 = index * 4 (word offset)
    add     $t3, $s0, $t2      # $t3 = address of current element
    lw      $t4, 0($t3)        # $t4 = current element

    addiu   $t5, $t0, -1       # $t5 = previous index
    sll     $t6, $t5, 2        # $t6 = previous index * 4 (word offset)
    add     $t7, $s0, $t6      # $t7 = address of previous element
    lw      $t8, 0($t7)        # $t8 = previous element

    bnez    $t4, p_check_sign  # If current element is not zero, check signs
    bnez    $t8, p_next        # If previous element is not zero, skip
    j       p_next             # Skip if both are zero
    nop

p_check_sign:
    bnez    $t8, p_compare     # If previous element is not zero, compare
    j       p_next             # Skip if previous element is zero
    nop

p_compare:
    slt     $t9, $t4, $zero    # $t9 = current element < 0
    slt     $t1, $t8, $zero    # $t1 = previous element < 0
    bne     $t9, $t1, p_count  # If signs are different, count pair
    j       p_next             # Otherwise, skip
    nop

p_count:
    addiu   $v0, $v0, 1        # Increment pair count

p_next:
    addiu   $t0, $t0, 1        # Increment index
    j       p_loop             # Repeat loop
    nop

p_done:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop