probe:
    addiu   $sp, $sp, -16      # Allocate 16 bytes on stack (8-byte aligned)
    sw      $ra, 12($sp)       # Save return address
    sw      $s0, 8($sp)        # Save $s0
    sw      $s1, 4($sp)        # Save $s1
    sw      $s2, 0($sp)        # Save $s2

    move    $s0, $a0           # $s0 = operand1
    move    $s1, $a1           # $s1 = operand2
    add     $s2, $s0, $s1      # $s2 = sum

    slt     $at, $s0, $zero    # Is operand1 negative?
    slt     $t0, $s1, $zero    # Is operand2 negative?
    slt     $t1, $s2, $zero    # Is sum negative?

    beq     $at, $t0, p_no_overflow  # If both operands have same sign, no overflow
    nop

    bne     $at, $t1, p_overflow_pos # If sum sign differs from operand1, positive overflow
    nop

    bne     $t0, $t1, p_overflow_neg # If sum sign differs from operand2, negative overflow
    nop

    j       p_no_overflow      # If none of the above, no overflow
    nop

p_overflow_pos:
    li      $v0, 0x7FFFFFFF    # Return max positive value
    j       p_return
    nop

p_overflow_neg:
    li      $v0, 0x80000000    # Return min negative value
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
    jr      $ra                # Return
    nop