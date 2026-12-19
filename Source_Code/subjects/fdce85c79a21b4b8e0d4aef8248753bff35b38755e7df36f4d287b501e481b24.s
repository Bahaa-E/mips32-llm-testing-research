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

    beqz    $s1, p_done        # If length is 0, skip to done
    nop

    lw      $t0, 0($s0)        # Load first element into $t0
    addiu   $s0, $s0, 4        # Move to next element
    addiu   $s1, $s1, -1       # Decrement length
    p_loop:
        beqz    $s1, p_done    # If length is 0, skip to done
        nop

        lw      $t1, 0($s0)    # Load next element into $t1
        slt     $t2, $t0, $zero # $t2 = ($t0 < 0) ? 1 : 0
        slt     $t3, $t1, $zero # $t3 = ($t1 < 0) ? 1 : 0
        bne     $t2, $t3, p_inc_count # If signs are different, increment count
        nop

        addiu   $s0, $s0, 4    # Move to next element
        move    $t0, $t1       # $t0 = $t1 for next iteration
        addiu   $s1, $s1, -1   # Decrement length
        j       p_loop
        nop

    p_inc_count:
        addiu   $v0, $v0, 1    # Increment count of opposite sign pairs
        addiu   $s0, $s0, 4    # Move to next element
        move    $t0, $t1       # $t0 = $t1 for next iteration
        addiu   $s1, $s1, -1   # Decrement length
        j       p_loop
        nop

    p_done:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop