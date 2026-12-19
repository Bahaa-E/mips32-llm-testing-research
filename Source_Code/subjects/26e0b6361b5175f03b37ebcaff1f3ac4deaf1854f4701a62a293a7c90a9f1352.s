probe:
    addiu   $sp, $sp, -8          # Allocate 8 bytes on the stack (8-byte alignment)
    sw      $ra, 0($sp)           # Save return address
    sw      $s0, 4($sp)           # Save $s0 (preserving $s0-$s7 starts with $s0)

    move    $s0, $a0              # $s0 = x (value to rotate)
    move    $t0, $a1              # $t0 = k (rotation amount)

    slt     $t1, $t0, 32          # Check if k < 32 (should always be true given constraints)
    beqz    $t1, p_done           # If k >= 32 (should not happen), skip rotation
    nop

    sllv    $v0, $s0, $t0         # Rotate x left by k bits, result in $v0

p_done:
    lw      $s0, 4($sp)           # Restore $s0
    lw      $ra, 0($sp)           # Restore return address
    addiu   $sp, $sp, 8           # Deallocate stack space
    jr      $ra                   # Return to caller
    nop