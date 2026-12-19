probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = operand1
    move    $s1, $a1           # $s1 = operand2
    add     $s2, $s0, $s1      # $s2 = operand1 + operand2

    slt     $at, $s2, $s0      # Check if result < operand1 (overflow)
    bne     $at, $zero, p_overflow  # If overflow, handle saturation
    slt     $at, $s2, $s1      # Check if result < operand2 (overflow)
    bne     $at, $zero, p_overflow  # If overflow, handle saturation

    j       p_done             # No overflow, result is valid
    nop

p_overflow:
    slt     $at, $s0, $zero    # Check if operand1 is negative
    bne     $at, $zero, p_neg_sat  # If negative, saturate to -2^31
    move    $s2, 0x7FFFFFFF    # Saturate to 2^31 - 1
    j       p_done
    nop

p_neg_sat:
    lui     $s2, 0x8000        # Saturate to -2^31
    ori     $s2, $s2, 0x0000
    j       p_done
    nop

p_done:
    move    $v0, $s2           # Return result in $v0

    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop