probe:
    addiu   $sp, $sp, -8      # Allocate 8 bytes on the stack (8-byte alignment)
    sw      $ra, 4($sp)       # Save return address
    sw      $s0, 0($sp)       # Save $s0 (preserving $s0-$s7)

    move    $s0, $a0          # $s0 = x (value to rotate)
    move    $t0, $a1          # $t0 = k (rotation amount)

    sltu    $t1, $t0, 32      # Check if k < 32 (should always be true given constraints)
    beqz    $t1, p_done       # If k >= 32, skip rotation (though 0 ≤ k ≤ 31)
    nop

    sllv    $v0, $s0, $t0     # Rotate x left by k bits
    srlv    $t1, $s0, $t0     # Shift out the bits that wrapped around
    sll     $t1, $t1, 32      # Shift them back to the left
    sllv    $t2, $t1, $t0     # Align them correctly
    or      $v0, $v0, $t2     # Combine the two parts

p_done:
    lw      $s0, 0($sp)       # Restore $s0
    lw      $ra, 4($sp)       # Restore return address
    addiu   $sp, $sp, 8       # Deallocate stack space
    jr      $ra               # Return to caller
    nop