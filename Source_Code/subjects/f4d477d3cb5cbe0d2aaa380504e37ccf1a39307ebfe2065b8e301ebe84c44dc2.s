probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = first word
    move    $s1, $a1           # $s1 = second word
    move    $s2, $a2           # $s2 = third word

    slt     $t0, $s0, $s1      # $t0 = ($s0 < $s1) ? 1 : 0
    movn    $s0, $s1, $t0      # If $t0 == 1, $s0 = $s1
    slt     $t0, $s1, $s2      # $t0 = ($s1 < $s2) ? 1 : 0
    movn    $s1, $s2, $t0      # If $t0 == 1, $s1 = $s2
    slt     $t0, $s0, $s1      # $t0 = ($s0 < $s1) ? 1 : 0
    movn    $v0, $s1, $t0      # If $t0 == 1, $v0 = $s1 (median)
    movz    $v0, $s0, $t0      # If $t0 == 0, $v0 = $s0 (median)

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    nop                        # Explicit NOP after stack deallocation
    jr      $ra                # Return to caller
    nop                        # Explicit NOP after control transfer