probe:
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0
    sw      $s1, 4($sp)            # Save $s1
    sw      $s2, 0($sp)            # Save $s2

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $s2, 0                 # $s2 = distinct count
    li      $t0, 0                 # $t0 = index
    li      $t1, 0                 # $t1 = temp for value comparison
    li      $t2, 0                 # $t2 = flag for duplicate

p_loop:
    bge     $t0, $s1, p_done       # If index >= length, exit loop
    nop

    sll     $t3, $t0, 2            # $t3 = index * 4 (word offset)
    add     $t3, $s0, $t3          # $t3 = address of current element
    lw      $t1, 0($t3)            # $t1 = current element value

    move    $t2, $zero             # Reset duplicate flag
    li      $t4, 0                 # $t4 = inner loop index

p_inner_loop:
    bge     $t4, $t0, p_inner_done # If inner index >= outer index, exit inner loop
    nop

    sll     $t5, $t4, 2            # $t5 = inner index * 4 (word offset)
    add     $t5, $s0, $t5          # $t5 = address of inner element
    lw      $t6, 0($t5)            # $t6 = inner element value

    beq     $t1, $t6, p_duplicate  # If values are equal, set duplicate flag
    nop

    addi    $t4, $t4, 1            # Increment inner loop index
    j       p_inner_loop           # Continue inner loop
    nop

p_duplicate:
    ori     $t2, $t2, 1            # Set duplicate flag
    j       p_inner_done           # Exit inner loop early
    nop

p_inner_done:
    beqz    $t2, p_increment       # If not duplicate, increment distinct count
    nop

    addi    $t0, $t0, 1            # Increment outer loop index
    j       p_loop                 # Continue outer loop
    nop

p_increment:
    addi    $s2, $s2, 1            # Increment distinct count
    addi    $t0, $t0, 1            # Increment outer loop index
    j       p_loop                 # Continue outer loop
    nop

p_done:
    move    $v0, $s2               # Return distinct count in $v0

    lw      $s2, 0($sp)            # Restore $s2
    lw      $s1, 4($sp)            # Restore $s1
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space

    jr      $ra                    # Return to caller
    nop