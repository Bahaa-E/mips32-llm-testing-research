probe:
    addiu   $sp, $sp, -8      # Allocate 8 bytes on stack (8-byte alignment)
    sw      $ra, 0($sp)       # Save return address
    sw      $s0, 4($sp)       # Save $s0 (will be used as a temp register)

    move    $s0, $a0          # $s0 = x (value to rotate)
    move    $t0, $a1          # $t0 = k (rotation amount)

    sltu    $t1, $t0, 32      # Check if k < 32 (should always be true per problem statement)
    beqz    $t1, p_done       # If k >= 32 (shouldn't happen), skip rotation (educational guard)
    nop

    sllv    $v0, $s0, $t0     # Rotate x left by k bits, result in $v0
    sll     $t1, $s0, $t0     # Shift left by k (for high bits)
    srlv    $t2, $s0, $t0     # Shift right by (32 - k) to get wrapped bits
    subu    $t3, $zero, $t0   # 32 - k (using subtraction for educational clarity)
    srlv    $t2, $s0, $t3     # Correctly shift right by (32 - k)
    or      $v0, $t1, $t2     # Combine high and wrapped bits

p_done:
    lw      $s0, 4($sp)       # Restore $s0
    lw      $ra, 0($sp)       # Restore return address
    addiu   $sp, $sp, 8       # Deallocate stack space
    jr      $ra               # Return to caller
    nop