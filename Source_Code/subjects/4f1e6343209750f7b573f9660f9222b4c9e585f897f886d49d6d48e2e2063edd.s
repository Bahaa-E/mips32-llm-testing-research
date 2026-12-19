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

p_loop:
    beqz    $s0, p_done            # If length is 0, arrays are equal, exit loop
    nop                            # Delay slot (nop after branch)

    # Load elements from both arrays
    lw      $s1, 0($a0)            # $s1 = element from array1
    lw      $s2, 0($a1)            # $s2 = element from array2

    # Compare elements
    slt     $s3, $s1, $s2          # $s3 = 1 if $s1 < $s2, else 0
    slt     $s4, $s2, $s1          # $s4 = 1 if $s2 < $s1, else 0

    bnez    $s3, p_less            # If $s1 < $s2, return -1
    nop                            # Delay slot (nop after branch)
    bnez    $s4, p_greater         # If $s2 < $s1, return 1
    nop                            # Delay slot (nop after branch)

    # If elements are equal, continue to next iteration
    addiu   $a0, $a0, 4            # Move to next element in array1
    addiu   $a1, $a1, 4            # Move to next element in array2
    addiu   $s0, $s0, -1           # Decrement loop counter
    b       p_loop                 # Repeat loop
    nop                            # Delay slot (nop after branch)

p_less:
    li      $v0, -1                # Set result to -1
    b       p_exit                 # Exit procedure
    nop                            # Delay slot (nop after branch)

p_greater:
    li      $v0, 1                 # Set result to 1
    b       p_exit                 # Exit procedure
    nop                            # Delay slot (nop after branch)

p_done:
    # Arrays are equal, result is already 0 in $v0

p_exit:
    # Restore saved registers and return
    lw      $s4, 0($sp)            # Restore $s4
    lw      $s3, 4($sp)            # Restore $s3
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address
    addiu   $sp, $sp, 24           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop                            # Delay slot (nop after return)