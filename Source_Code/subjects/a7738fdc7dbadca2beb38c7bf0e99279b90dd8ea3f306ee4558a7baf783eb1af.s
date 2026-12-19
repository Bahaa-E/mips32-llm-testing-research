probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $v0, 1             # Assume nondecreasing (result = 1)
    beqz    $s1, p_done        # If length is 0, done (trivial case)
    nop

    li      $s2, 0             # $s2 = index (start at 0)

p_loop:
    sll     $t0, $s2, 2        # $t0 = index * 4 (word offset)
    add     $t0, $s0, $t0      # $t0 = address of current element
    lw      $t1, 0($t0)        # $t1 = current element
    addi    $s2, $s2, 1        # Increment index
    bge     $s2, $s1, p_done   # If index >= length, done
    nop

    sll     $t0, $s2, 2        # $t0 = (index + 1) * 4 (next word offset)
    add     $t0, $s0, $t0      # $t0 = address of next element
    lw      $t2, 0($t0)        # $t2 = next element

    slt     $t3, $t2, $t1      # Check if next < current
    bnez    $t3, p_false       # If next < current, not nondecreasing
    nop

    j       p_loop             # Continue checking
    nop

p_false:
    li      $v0, 0             # Set result to 0 (not nondecreasing)
    j       p_done             # Jump to done
    nop

p_done:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop