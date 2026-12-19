probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = operand1
    move    $s1, $a1           # $s1 = operand2
    add     $s2, $s0, $s1      # $s2 = operand1 + operand2

    slt     $at, $s0, $zero    # Is operand1 negative?
    slt     $t0, $s1, $zero    # Is operand2 negative?
    slt     $t1, $s2, $zero    # Is result negative?

    beq     $at, $t0, p_no_overflow # If both operands have same sign, no overflow
    bne     $at, $t1, p_overflow   # If result sign differs from operand1, overflow
    nop

p_no_overflow:
    move    $v0, $s2           # No overflow, return result
    j       p_exit
    nop

p_overflow:
    bnez    $at, p_neg_sat     # If operand1 is negative, saturate to -2^31
    nop
    li      $v0, 0x7FFFFFFF    # Saturate to 2^31 - 1
    j       p_exit
    nop

p_neg_sat:
    li      $v0, 0x80000000    # Saturate to -2^31

p_exit:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return
    nop