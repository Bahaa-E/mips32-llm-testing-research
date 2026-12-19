probe:
    addiu   $sp, $sp, -24          # Allocate 24 bytes on stack (8-byte aligned)
    sw      $ra, 20($sp)           # Save return address
    sw      $s0, 16($sp)           # Save $s0
    sw      $s1, 12($sp)           # Save $s1
    sw      $s2, 8($sp)            # Save $s2
    sw      $s3, 4($sp)            # Save $s3
    sw      $s4, 0($sp)            # Save $s4

    move    $s0, $a0               # $s0 = array1 base pointer
    move    $s1, $a1               # $s1 = array2 base pointer
    move    $s2, $a2               # $s2 = length

    li      $v0, 0                 # Initialize result to 0
    beqz    $s2, p_done            # If length is 0, arrays are equal
    nop

p_loop:
    lw      $s3, 0($s0)            # Load element from array1
    lw      $s4, 0($s1)            # Load element from array2

    slt     $s5, $s3, $s4          # Set $s5 if $s3 < $s4
    slti    $s6, $s5, 1            # $s6 = -1 if $s3 < $s4
    sgt     $s5, $s3, $s4          # Set $s5 if $s3 > $s4
    slti    $s7, $s5, 1            # $s7 = 1 if $s3 > $s4

    bne     $s6, $zero, p_lt       # If $s3 < $s4, return -1
    bne     $s7, $zero, p_gt       # If $s3 > $s4, return 1
    nop

    addiu   $s0, $s0, 4            # Move to next element in array1
    addiu   $s1, $s1, 4            # Move to next element in array2
    addiu   $s2, $s2, -1           # Decrement length
    bnez    $s2, p_loop            # Repeat if length > 0
    nop

p_done:
    move    $v0, $zero             # Return 0 if all elements were equal
    j       p_exit                # Exit procedure
    nop

p_lt:
    li      $v0, -1                # Return -1
    j       p_exit                # Exit procedure
    nop

p_gt:
    li      $v0, 1                 # Return 1
    j       p_exit                # Exit procedure
    nop

p_exit:
    lw      $s4, 0($sp)            # Restore $s4
    lw      $s3, 4($sp)            # Restore $s3
    lw      $s2, 8($sp)            # Restore $s2
    lw      $s1, 12($sp)           # Restore $s1
    lw      $s0, 16($sp)           # Restore $s0
    lw      $ra, 20($sp)           # Restore return address
    addiu   $sp, $sp, 24           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop