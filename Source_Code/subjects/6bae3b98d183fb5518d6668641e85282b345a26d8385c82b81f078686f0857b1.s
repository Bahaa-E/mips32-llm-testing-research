probe:
    # Save caller-saved registers and set up stack alignment
    addiu   $sp, $sp, -24
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)
    sw      $s3, 0($sp)

    # Initialize variables
    li      $s0, 0          # $s0 = max_length (result)
    li      $s1, 0          # $s1 = current_length
    li      $s2, -1         # $s2 = previous_value (initialize to invalid)
    move    $s3, $a0        # $s3 = base address
    move    $s4, $a1        # $s4 = length

    # Handle edge case: empty array
    beqz    $s4, p_done     # if length == 0, jump to done
    nop

p_loop:
    # Load current element
    sll     $t0, $s5, 2     # $t0 = offset = $s5 * 4
    addu    $t1, $s3, $t0   # $t1 = address of current element
    lw      $t2, 0($t1)     # $t2 = current element

    # Compare with previous element
    beq     $t2, $s2, p_extend  # if current == previous, extend run
    nop

    # New run starts
    li      $s1, 1          # reset current_length to 1
    move    $s2, $t2        # update previous_value

    # Update max_length if necessary
    bgtu    $s1, $s0, p_update_max
    nop
    j       p_next
    nop

p_extend:
    # Extend current run
    addiu   $s1, $s1, 1     # increment current_length

p_update_max:
    move    $s0, $s1        # update max_length

p_next:
    # Move to next element
    addiu   $s5, $s5, 1     # increment index
    blt     $s5, $s4, p_loop # if index < length, continue loop
    nop

p_done:
    # Restore registers and return
    move    $v0, $s0        # return max_length in $v0
    lw      $s3, 0($sp)
    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $ra, 16($sp)
    addiu   $sp, $sp, 24
    jr      $ra             # return
    nop