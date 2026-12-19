probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = base address of array
    move    $s1, $a1           # $s1 = length of array
    li      $s2, 0             # $s2 = counter for strict rises
    li      $v0, 0             # Initialize result to 0

    beqz    $s1, p_done        # If length is 0, exit
    nop

    addi    $t0, $s0, 4        # $t0 = address of second element
    lw      $t1, 0($s0)        # $t1 = first element
    lw      $t2, 0($t0)        # $t2 = second element

    p_loop:
    slt     $t3, $t1, $t2      # Check if $t1 < $t2
    beqz    $t3, p_next        # If not, skip increment
    nop
    addi    $v0, $v0, 1        # Increment strict rises count

    p_next:
    addi    $s0, $s0, 4        # Move to next element
    addi    $t0, $t0, 4        # Move to next element
    lw      $t1, 0($t0)        # Load next element into $t1
    lw      $t2, 4($t0)        # Load element after next into $t2

    addi    $s1, $s1, -1       # Decrement length
    bnez    $s1, p_loop        # If length > 0, continue loop
    nop

    p_done:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop