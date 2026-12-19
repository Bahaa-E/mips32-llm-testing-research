probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    move    $s0, $a0           # $s0 = x

    add     $v0, $s0, $a1      # $v0 = x + y
    nop

    li      $at, 2             # Load immediate 2 into $at
    div     $v0, $at           # Divide sum by 2 (LO = quotient, HI = remainder)
    nop

    mflo    $v0                # Move quotient from LO to $v0
    nop

    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop