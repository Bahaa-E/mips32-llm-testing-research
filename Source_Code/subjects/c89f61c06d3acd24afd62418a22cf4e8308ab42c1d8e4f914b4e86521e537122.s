probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $s2, 0             # $s2 = counter for strict rises
    li      $v0, 0             # Initialize result to 0

    beqz    $s1, p_done        # If length is 0, exit
    nop

    addi    $t0, $zero, 1      # $t0 = 1 (for loop counter)

p_loop:
    bge     $t0, $s1, p_done   # If $t0 >= length, exit loop
    nop

    sll     $t1, $t0, 2        # $t1 = $t0 * 4 (word offset)
    add     $t1, $s0, $t1      # $t1 = address of current element
    lw      $t2, 0($t1)        # $t2 = current element

    addi    $t3, $t0, 1        # $t3 = $t0 + 1 (next index)
    bge     $t3, $s1, p_end    # If next index >= length, end loop
    nop

    sll     $t4, $t3, 2        # $t4 = $t3 * 4 (next word offset)
    add     $t4, $s0, $t4      # $t4 = address of next element
    lw      $t5, 0($t4)        # $t5 = next element

    slt     $t6, $t2, $t5      # $t6 = 1 if current < next, else 0
    bnez    $t6, p_inc         # If strict rise, increment counter
    nop

    j       p_end              # Otherwise, skip increment
    nop

p_inc:
    addi    $s2, $s2, 1        # Increment strict rise counter

p_end:
    addi    $t0, $t0, 1        # Increment loop counter
    j       p_loop             # Repeat loop
    nop

p_done:
    move    $v0, $s2           # Move result to $v0

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space

    jr      $ra                # Return to caller
    nop