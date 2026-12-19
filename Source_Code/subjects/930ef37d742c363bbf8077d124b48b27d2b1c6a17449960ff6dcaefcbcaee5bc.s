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
    move    $s0, $a2               # $s0 = array length
    li      $v0, 0                 # $v0 = result (0 by default)
    beqz    $s0, p_done            # If length is 0, arrays are equal
    nop

p_loop:
    # Load elements from both arrays
    sll     $s1, $s0, 2            # $s1 = offset = length * 4
    subu    $s1, $s1, 4            # $s1 = offset - 4 (current element)
    lw      $s2, 0($a0, $s1)       # $s2 = element from array1
    lw      $s3, 0($a1, $s1)       # $s3 = element from array2

    # Compare elements
    slt     $s4, $s2, $s3          # $s4 = 1 if $s2 < $s3
    slti    $v0, $s4, 1            # If $s2 < $s3, return -1
    bnez    $v0, p_done            # If $v0 is set, exit
    nop

    slt     $s4, $s3, $s2          # $s4 = 1 if $s3 < $s2
    slti    $v0, $s4, -1           # If $s3 < $s2, return 1
    bnez    $v0, p_done            # If $v0 is set, exit
    nop

    # If elements are equal, continue to next iteration
    subi    $s0, $s0, 1            # Decrement loop counter
    bnez    $s0, p_loop            # If counter not zero, continue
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