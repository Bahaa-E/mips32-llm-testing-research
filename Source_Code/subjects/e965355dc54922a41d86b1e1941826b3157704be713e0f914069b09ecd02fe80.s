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
    slt     $t0, $s2, $s1       # Check if index < length
    beqz    $t0, p_done        # If index >= length, done
    nop

    lw      $t1, 0($s0)        # $t1 = current element (array[0])
    addiu   $s2, $s2, 1        # Increment index
    sll     $t2, $s2, 2        # $t2 = index * 4 (byte offset)
    addu    $t2, $s0, $t2      # $t2 = address of next element
    lw      $t3, 0($t2)        # $t3 = next element (array[index])

    slt     $t4, $t1, $t3      # Check if current < next
    bnez    $t4, p_next        # If true, continue
    nop

    li      $v0, 0             # If not true, set result = 0
    j       p_done             # Jump to done
    nop

p_next:
    j       p_loop             # Continue loop
    nop

p_done:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop