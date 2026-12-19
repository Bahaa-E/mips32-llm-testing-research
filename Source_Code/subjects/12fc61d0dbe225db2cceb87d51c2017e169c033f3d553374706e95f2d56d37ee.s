probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    move    $s0, $a0           # $s0 = x ($a0)

    add     $v0, $s0, $a1      # $v0 = x + y
    nop                        # Explicit nop after control transfer

    p_divide:
        sll    $t0, $v0, 31    # $t0 = ($v0 < 0) ? 1 : 0
        srl    $v0, $v0, 1     # $v0 = ($v0 + $t0) / 2
        nop                    # Explicit nop after control transfer

    move    $a0, $s0           # Restore $a0 (not necessary but for clarity)
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return
    nop                        # Explicit nop after control transfer