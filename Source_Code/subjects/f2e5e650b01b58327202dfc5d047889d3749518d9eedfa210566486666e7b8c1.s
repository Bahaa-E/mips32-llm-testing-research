probe:
    # Save caller-saved registers and set up stack alignment
    addiu   $sp, $sp, -24          # Allocate 24 bytes on stack (8-byte alignment)
    sw      $ra, 20($sp)           # Save return address
    sw      $s0, 16($sp)           # Save $s0
    sw      $s1, 12($sp)           # Save $s1
    sw      $s2, 8($sp)            # Save $s2
    sw      $s3, 4($sp)            # Save $s3
    sw      $s4, 0($sp)            # Save $s4

    # Initialize loop counter and result
    move    $s0, $a2               # $s0 = array length (common length)
    li      $v0, 0                 # $v0 = result (0 by default, indicates equality)
    beqz    $s0, p_done            # If length is 0, arrays are equal, exit
    nop

p_loop:
    # Load elements from both arrays
    sll     $s1, $s0, 2            # $s1 = offset = length * 4 (word size)
    subu    $s1, $s1, 4            # $s1 = offset - 4 (current element offset)
    lw      $s2, 0($a0, $s1)       # $s2 = element from array1
    lw      $s3, 0($a1, $s1)       # $s3 = element from array2

    # Compare elements
    slt     $s4, $s2, $s3          # $s4 = 1 if $s2 < $s3, else 0
    sltu    $s5, $s3, $s2          # $s5 = 1 if $s3 < $s2, else 0

    # Update result based on comparison
    bnez    $s4, p_less            # If $s2 < $s3, result is -1
    nop
    bnez    $s5, p_greater         # If $s3 < $s2, result is 1
    nop
    b       p_next                 # If equal, continue to next element
    nop

p_less:
    li      $v0, -1                # Set result to -1
    b       p_done                 # Exit procedure
    nop

p_greater:
    li      $v0, 1                 # Set result to 1
    b       p_done                 # Exit procedure
    nop

p_next:
    subi    $s0, $s0, 1            # Decrement loop counter
    bnez    $s0, p_loop            # Continue loop if counter > 0
    nop

p_done:
    # Restore saved registers and return
    lw      $s4, 0($sp)            # Restore $s4
    lw      $s3, 4($sp)            # Restore $s3
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address
    addiu   $sp, $sp, 24           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop