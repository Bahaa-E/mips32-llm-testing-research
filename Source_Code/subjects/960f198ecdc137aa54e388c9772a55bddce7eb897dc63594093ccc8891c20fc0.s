probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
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

    and     $t2, $at, $t0      # Both operands negative?
    and     $t3, $t1, $t2      # Result negative and both operands negative?
    bnez    $t3, p_overflow_neg  # Overflow if all conditions met
    nop

    or      $t4, $at, $t0      # Either operand negative?
    and     $t5, $t1, $t4      # Result positive and either operand negative?
    bnez    $t5, p_overflow_pos  # Overflow if all conditions met
    nop

    j       p_no_overflow      # No overflow
    nop

p_overflow_neg:
    li      $v0, 0x80000000     # Return 0x80000000 (min int)
    j       p_return
    nop

p_overflow_pos:
    li      $v0, 0x7FFFFFFF     # Return 0x7FFFFFFF (max int)
    j       p_return
    nop

p_no_overflow:
    move    $v0, $s2           # Return the sum

p_return:
    lw      $s2, 0($sp)        # Restore $s2
    lw      $s1, 4($sp)        # Restore $s1
    lw      $s0, 8($sp)        # Restore $s0
    lw      $ra, 12($sp)       # Restore return address
    addiu   $sp, $sp, 16       # Deallocate stack space
    jr      $ra                # Return to caller
    nop