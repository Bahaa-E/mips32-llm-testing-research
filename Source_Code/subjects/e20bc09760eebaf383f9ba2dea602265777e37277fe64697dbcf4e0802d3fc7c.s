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

p_loop:
    lw      $t0, 0($s0)        # Load current element into $t0
    addiu   $s0, $s0, 4        # Move to next element
    addiu   $s1, $s1, -1       # Decrement length
    beqz    $s1, p_done        # If length is 0, exit loop
    nop

    lw      $t1, 0($s0)        # Load next element into $t1
    slt     $t2, $t0, $zero    # $t2 = 1 if $t0 < 0, else 0
    slt     $t3, $t1, $zero    # $t3 = 1 if $t1 < 0, else 0
    bne     $t2, $t3, p_inc    # If signs are different, increment counter
    nop
    bnez    $t0, p_loop        # If $t0 is not zero, continue loop
    nop
    beqz    $t1, p_loop        # If $t1 is zero, continue loop
    nop
    j       p_loop             # Continue loop
    nop

p_inc:
    addiu   $v0, $v0, 1        # Increment result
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