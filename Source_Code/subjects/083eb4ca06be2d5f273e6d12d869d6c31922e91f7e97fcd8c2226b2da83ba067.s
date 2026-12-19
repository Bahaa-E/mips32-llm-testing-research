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

    beqz    $s1, p_done        # If length is 0, skip loop
    nop

    li      $t0, 1             # $t0 = index (start from 1)

p_loop:
    sll     $t1, $t0, 2        # $t1 = index * 4 (word offset)
    add     $t1, $s0, $t1      # $t1 = address of current element
    lw      $t2, 0($t1)        # $t2 = current element

    bge     $t2, $zero, p_next # If current element is non-negative, skip
    nop

    sub     $t1, $t0, 1        # $t1 = index - 1
    sll     $t1, $t1, 2        # $t1 = (index - 1) * 4 (word offset)
    add     $t1, $s0, $t1      # $t1 = address of previous element
    lw      $t3, 0($t1)        # $t3 = previous element

    bge     $t3, $zero, p_next # If previous element is non-negative, skip
    nop

    neg     $t3, $t3           # Negate previous element
    seq     $t4, $t2, $t3      # Check if current == -previous
    bnez    $t4, p_count       # If true, count the pair
    nop

    j       p_next             # Otherwise, skip counting
    nop

p_count:
    addi    $v0, $v0, 1        # Increment pair count

p_next:
    addi    $t0, $t0, 1        # Increment index
    blt     $t0, $s1, p_loop   # Loop if index < length
    nop

p_done:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop