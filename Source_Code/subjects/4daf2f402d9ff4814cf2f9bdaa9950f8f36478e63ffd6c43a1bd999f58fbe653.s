probe:
    addiu   $sp, $sp, -24          # Allocate 24 bytes on stack (8-byte aligned)
    sw      $ra, 20($sp)           # Save return address
    sw      $s0, 16($sp)           # Save $s0
    sw      $s1, 12($sp)           # Save $s1
    sw      $s2, 8($sp)            # Save $s2
    sw      $s3, 4($sp)            # Save $s3
    sw      $s4, 0($sp)            # Save $s4

    move    $s0, $a0               # $s0 = base address of array
    move    $s1, $a1               # $s1 = length of array
    li      $v0, 0                 # Initialize max sum to 0
    li      $s2, 0                 # Initialize current sum to 0
    li      $s3, 0                 # Initialize loop index to 0

p_loop:
    bge     $s3, $s1, p_end        # If index >= length, end loop
    nop

    sll     $s4, $s3, 2            # $s4 = index * 4 (word offset)
    add     $s4, $s4, $s0          # $s4 = base + offset (address of current element)
    lw      $s5, 0($s4)            # Load current element into $s5

    add     $s2, $s2, $s5          # Update current sum
    slt     $s4, $s2, $v0          # Is current sum < max sum?
    movn    $s2, $v0, $s4          # If yes, reset current sum to max sum
    nop

    sgt     $s4, $s5, $zero        # Is current element > 0?
    movz    $s2, $s5, $s4          # If yes and current sum < current element, reset current sum to current element
    nop

    sgt     $s4, $s2, $v0          # Is current sum > max sum?
    movn    $v0, $s2, $s4          # If yes, update max sum
    nop

    addi    $s3, $s3, 1            # Increment loop index
    j       p_loop                 # Repeat loop
    nop

p_end:
    lw      $s4, 0($sp)            # Restore $s4
    lw      $s3, 4($sp)            # Restore $s3
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address
    addiu   $sp, $sp, 24           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop