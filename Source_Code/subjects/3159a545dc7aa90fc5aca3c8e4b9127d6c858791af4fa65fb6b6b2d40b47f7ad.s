probe:
    addiu   $sp, $sp, -8      # Allocate 8 bytes on stack (8-byte alignment)
    sw      $ra, 0($sp)       # Save return address
    sw      $s0, 4($sp)       # Save $s0 (only one temp register needed)

    move    $s0, $a0          # $s0 = x (value to rotate)
    move    $t0, $a1          # $t0 = k (rotation amount)

    sltu    $t1, $t0, 32      # Check if k < 32 (always true for 0 ≤ k ≤ 31)
    beqz    $t1, p_done       # If k >= 32 (impossible), skip rotation (educational)
    nop

    sllv    $v0, $s0, $t0     # Rotate x left by k bits
    srlv    $t1, $s0, $t0     # Shift out the bits that wrapped around
    sll     $t2, $t1, 32 - 8  # Shift them back to the correct position (32-k)
    or      $v0, $v0, $t2     # Combine the two parts

p_done:
    lw      $s0, 4($sp)       # Restore $s0
    lw      $ra, 0($sp)       # Restore return address
    addiu   $sp, $sp, 8       # Deallocate stack space
    jr      $ra               # Return to caller
    nop