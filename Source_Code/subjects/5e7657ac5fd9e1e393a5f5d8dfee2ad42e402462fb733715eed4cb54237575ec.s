probe:
    addiu   $sp, $sp, -8      # Allocate 8 bytes on the stack (8-byte alignment)
    sw      $ra, 4($sp)       # Save return address
    sw      $s0, 0($sp)       # Save $s0 (preserving $s0-$s7 starts with $s0)

    move    $s0, $a0          # $s0 = x (value to rotate)
    move    $t0, $a1          # $t0 = k (rotation amount)

    sltu    $t1, $t0, 32      # Check if k < 32 (should always be true per problem statement)
    beqz    $t1, p_done       # If k >= 32, skip rotation (though spec says 0 ≤ k ≤ 31)
    nop

    sllv    $v0, $s0, $t0     # Rotate x left by k bits
    sll     $t1, $s0, $t0     # Compute high bits shifted out
    srlv    $t2, $s0, $t0     # Compute low bits shifted in
    andi    $t2, $t2, 0xFFFFFFFF # Mask to 32 bits (redundant but explicit)
    or      $v0, $t1, $t2     # Combine high and low bits

p_done:
    lw      $s0, 0($sp)       # Restore $s0
    lw      $ra, 4($sp)       # Restore return address
    addiu   $sp, $sp, 8       # Deallocate stack space
    jr      $ra               # Return
    nop