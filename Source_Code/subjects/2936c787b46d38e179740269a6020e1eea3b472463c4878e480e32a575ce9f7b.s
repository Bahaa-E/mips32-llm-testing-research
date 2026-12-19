probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    move    $s0, $a0           # $s0 = x

    add     $v0, $s0, $a1      # $v0 = x + y
    nop

    li      $at, 1             # Load 1 into $at (for odd adjustment)
    jr      p_even_check       # Jump to check if sum is even
    nop

p_even_check:
    andi    $t0, $v0, 1        # Check if sum is even ($t0 = $v0 & 1)
    beqz    $t0, p_is_even     # If even, branch to p_is_even
    nop

    sub     $v0, $v0, $at      # If odd, subtract 1 to make it even

p_is_even:
    sra     $v0, $v0, 1        # $v0 = ($v0 / 2) (arithmetic right shift)
    nop

    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop