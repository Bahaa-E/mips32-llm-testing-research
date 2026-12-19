probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    move    $s0, $a0           # Move argument to $s0

    li      $v0, 32            # Assume 32 trailing zeros if input is 0
    beqz    $s0, p_return      # If $s0 is 0, return 32
    nop

p_loop:
    andi    $t0, $s0, 1        # Check least significant bit
    bnez    $t0, p_done        # If bit is 1, exit loop
    nop

    srl     $s0, $s0, 1        # Shift right by 1
    addi    $v0, $v0, -1       # Decrement count
    bnez    $s0, p_loop        # Repeat if not zero
    nop

p_done:
    j       p_return           # Jump to return
    nop

p_return:
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop