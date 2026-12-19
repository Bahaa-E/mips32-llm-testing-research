probe:
    # Save caller-saved registers and set up stack alignment
    addiu   $sp, $sp, -24
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)
    sw      $s3, 0($sp)

    # Initialize variables
    li      $s0, 0          # $s0 = max_run_length (result)
    li      $s1, 0          # $s1 = current_run_length
    move    $s2, $a0        # $s2 = base (array pointer)
    move    $s3, $a1        # $s3 = length (array length)

    # Handle edge case: empty array
    beqz    $s3, p_done     # if length == 0, jump to done
    nop

p_loop:
    # Check if we've reached the end of the array
    beqz    $s3, p_update_max
    nop

    # Load current element
    lw      $t0, 0($s2)     # $t0 = current element

    # Decrement length counter
    addi    $s3, $s3, -1    # length--

    # Load next element (if exists)
    bnez    $s3, p_load_next
    li      $t1, 0          # if no next element, set to 0
    j       p_compare
    nop

p_load_next:
    lw      $t1, 4($s2)     # $t1 = next element
    addiu   $s2, $s2, 4     # base++

p_compare:
    # Compare current and next elements
    bne     $t0, $t1, p_reset_run
    nop

    # If equal, increment current run length
    addi    $s1, $s1, 1     # current_run_length++
    j       p_loop
    nop

p_reset_run:
    # Update max run length if necessary
    bgtu    $s1, $s0, p_update_max
    nop
    j       p_continue
    nop

p_update_max:
    move    $s0, $s1        # max_run_length = current_run_length

p_continue:
    # Reset current run length
    li      $s1, 1          # current_run_length = 1
    move    $t0, $t1        # current element = next element

    # Continue loop
    bnez    $s3, p_loop     # if length > 0, continue
    nop

p_done:
    # Restore saved registers and return
    move    $v0, $s0        # return max_run_length in $v0
    lw      $s3, 0($sp)
    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $ra, 16($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop