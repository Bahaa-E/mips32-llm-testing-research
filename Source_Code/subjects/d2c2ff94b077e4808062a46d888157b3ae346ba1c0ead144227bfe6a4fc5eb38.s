probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    move    $s0, $a0           # $s0 = x
    add     $t0, $s0, $a1      # $t0 = x + y
    sll     $t1, $t0, 1        # $t1 = (x + y) * 2
    srl     $v0, $t1, 1        # $v0 = floor((x + y) / 2)
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    nop                        # Explicit NOP after control transfer
    jr      $ra                # Return to caller
    nop                        # Explicit NOP after control transfer